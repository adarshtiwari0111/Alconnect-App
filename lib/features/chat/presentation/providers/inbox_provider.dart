import 'dart:async';

import 'package:alconnect/features/chat/data/services/ChatService.dart';
import 'package:alconnect/models/MessageModel.dart';
import 'package:alconnect/services/SocketService.dart';
import 'package:alconnect/services/ChatDatabase.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:flutter/foundation.dart';
import 'package:alconnect/models/ChatModel.dart';

class InboxProvider extends ChangeNotifier {
  InboxProvider({
    required ChatService chatService,
    required SocketService socketService,
    required ITokenService tokenService,
  })  : _chatService = chatService,
        _socketService = socketService,
        _tokenService = tokenService;

  final ChatService _chatService;
  final SocketService _socketService;
  final ITokenService _tokenService;
  final ChatDatabase _chatDatabase = ChatDatabase();

  List<ChatModel> _allChats = const [];
  bool _isLoading = false;
  StreamSubscription<MessageModel>? _messageSubscription;
  StreamSubscription<Map<String, dynamic>>? _seenSubscription;
  StreamSubscription<Map<String, dynamic>>? _userStatusSubscription; // Track online status
  Timer? _periodicRefreshTimer;
  Timer? _socketRefreshThrottle; // Throttle rapid socket events
  bool _socketInitialized = false;
  final Map<String, String?> _readUpToLastMessageByChat = <String, String?>{};
  String? _currentUserId;
  final Map<String, bool> _userOnlineStatus = {}; // Track which users are online

  List<ChatModel> get allChats => _allChats;

  List<ChatModel> get unreadChats =>
      _allChats.where((chat) => chat.unreadCount > 0).toList();

  bool get isLoading => _isLoading;

  /// Get online status for a specific user
  bool isUserOnline(String userId) => _userOnlineStatus[userId] ?? false;

  Future<void> initialize() async {
    _currentUserId = await _tokenService.getUserId();

    // Load from local DB first for instant display (WhatsApp-like behavior)
    if (_currentUserId != null) {
      await _loadChatsFromLocalDB();
    }

    // Then fetch from server in background to sync new data
    await Future.wait<void>([
      loadChats(),
      _initializeSocket(),
    ]);
    _startPeriodicRefresh();
  }

  /// Load chats from local SQLite database for instant display
  Future<void> _loadChatsFromLocalDB() async {
    if (_currentUserId == null) return;

    try {
      final cachedChats = await _chatDatabase.getAllChats(_currentUserId!);
      final normalized = _applyUnreadSuppressions(cachedChats);
      normalized.sort((a, b) => _activityAt(b).compareTo(_activityAt(a)));
      _allChats = normalized;
      debugPrint('InboxProvider._loadChatsFromLocalDB: loaded ${cachedChats.length} chats from cache');
      notifyListeners();
    } catch (error) {
      debugPrint('Error loading chats from local DB: $error');
    }
  }

  Future<void> loadChats() async {
    if (_isLoading) return;

    debugPrint('InboxProvider.loadChats() called');
    _isLoading = true;
    notifyListeners();

    try {
      final chats = await _chatService.getUserChats();
      await _hydrateMissingPreviews(chats);

      // The backend's getUserChats endpoint never returns unreadCount per chat,
      // so we preserve any counts that were accumulated locally via socket events.
      // If the server ever starts returning a non-zero count, that value wins.
      final mergedChats = chats.map((serverChat) {
        if (serverChat.unreadCount > 0) return serverChat;
        final local = _allChats.firstWhere(
          (c) => c.id == serverChat.id,
          orElse: () => serverChat,
        );
        return local.unreadCount > 0
            ? serverChat.copyWith(unreadCount: local.unreadCount)
            : serverChat;
      }).toList();

      // Save merged data (with real unread counts) to the local database.
      if (_currentUserId != null) {
        try {
          await _chatDatabase.saveChats(mergedChats);
          debugPrint('InboxProvider: successfully saved ${mergedChats.length} chats to local DB');
        } catch (dbError) {
          debugPrint('ERROR: Failed to save chats to DB: $dbError');
        }
      }

      final normalized = _applyUnreadSuppressions(mergedChats);
      normalized.sort((a, b) => _activityAt(b).compareTo(_activityAt(a)));
      _allChats = normalized;
      debugPrint('InboxProvider.loadChats: loaded ${chats.length} chats');
    } catch (error) {
      debugPrint('Error loading chats: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void markChatOpened(ChatModel chat) {
    final chatId = chat.id.trim();
    if (chatId.isEmpty) return;

    final lastMessageId = _lastMessageId(chat);
    _readUpToLastMessageByChat[chatId] = lastMessageId;

    _allChats = _allChats
        .map((item) => item.id == chatId ? item.copyWith(unreadCount: 0) : item)
        .toList();

    // Update local database to reflect zero unread count
    unawaited(_chatDatabase.updateChatUnreadCount(chatId, 0));

    notifyListeners();
  }

  List<ChatModel> _applyUnreadSuppressions(List<ChatModel> chats) {
    final output = <ChatModel>[];

    for (final chat in chats) {
      final chatId = chat.id.trim();
      final knownReadUpToId = _readUpToLastMessageByChat[chatId];

      if (knownReadUpToId == null) {
        output.add(chat);
        continue;
      }

      final currentLastId = _lastMessageId(chat);

      // Keep local unread suppressed only while server last-message snapshot
      // has not advanced since user opened the chat.
      if (currentLastId == knownReadUpToId) {
        output.add(chat.copyWith(unreadCount: 0));
      } else {
        _readUpToLastMessageByChat.remove(chatId);
        output.add(chat);
      }
    }

    return output;
  }

  String? _lastMessageId(ChatModel chat) {
    final id = (chat.lastMessage?.id ?? chat.lastMessageId ?? '').trim();
    return id.isEmpty ? null : id;
  }

  Future<void> _hydrateMissingPreviews(List<ChatModel> chats) async {
    final targets = chats.where((chat) {
      final preview = (chat.lastMessage?.content ?? chat.currentMessage ?? '').trim();
      return preview.isEmpty;
    }).toList();

    if (targets.isEmpty) return;

    await Future.wait<void>(
      targets.map((chat) async {
        try {
          final messages = await _chatService.getChatMessages(chat.id, limit: 1);
          if (messages.isEmpty) return;

          final latest = messages.last;
          if (latest.content.trim().isNotEmpty) {
            chat.currentMessage = latest.content.trim();
          }
        } catch (_) {
          // Best-effort preview hydration.
        }
      }),
    );
  }

  Future<void> _initializeSocket() async {
    if (_socketInitialized) return;

    await _socketService.connect();
    
    // Throttle socket-triggered reloads to prevent excessive updates
    _messageSubscription = _socketService.onMessage.listen((message) {
      // WhatsApp-like: update unreadCount instantly
      if (_currentUserId != null && message.sender != _currentUserId) {
        final chatIndex = _allChats.indexWhere((c) => c.id == message.chatId);
        if (chatIndex != -1) {
          final chat = _allChats[chatIndex];
          // Only increment if chat is not open (not suppressed)
          final knownReadUpToId = _readUpToLastMessageByChat[chat.id];
          final isChatOpen = knownReadUpToId != null && (chat.lastMessageId == knownReadUpToId || chat.lastMessage?.id == knownReadUpToId);
          if (!isChatOpen) {
            final updated = chat.copyWith(
              unreadCount: (chat.unreadCount + 1),
              lastMessage: message,
              lastMessageId: message.id,
            );
            _allChats[chatIndex] = updated;
            notifyListeners();
          }
        }
      }
      _throttledLoadChats();
    });
    _seenSubscription = _socketService.onSeen.listen((_) {
      _throttledLoadChats();
    });

    // Listen to user online/offline status
    _userStatusSubscription = _socketService.onUserStatus.listen((data) {
      final userId = data['userId'] as String?;
      final status = data['status'] as String?;
      
      if (userId != null && status != null) {
        final isOnline = status == 'online' || status == 'active';
        _userOnlineStatus[userId] = isOnline;
        notifyListeners(); // Notify UI of online status changes
      }
    });

    _socketInitialized = true;
  }

  /// Throttles rapid socket events to prevent excessive reloads
  /// Only allows one reload per 3 seconds
  void _throttledLoadChats() {
    if (_socketRefreshThrottle != null) {
      // Already scheduled, ignore duplicate calls
      return;
    }

    // Execute immediately
    unawaited(loadChats());

    // Set throttle to prevent another refresh for 3 seconds
    _socketRefreshThrottle = Timer(const Duration(seconds: 3), () {
      _socketRefreshThrottle = null;
    });
  }

  void _startPeriodicRefresh() {
    _periodicRefreshTimer?.cancel();
    // Refresh every 60 seconds as a fallback (socket events are primary)
    _periodicRefreshTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      unawaited(loadChats());
    });
  }

  DateTime _activityAt(ChatModel chat) {
    final dynamic source =
    
        chat.lastMessage?.createdAt ?? chat.updatedAt ?? chat.createdAt;

    if (source is DateTime) {
      return source;
    }

    if (source is String) {
      final parsed = DateTime.tryParse(source);
      if (parsed != null) return parsed;
    }

    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    _seenSubscription?.cancel();
    _userStatusSubscription?.cancel();
    _periodicRefreshTimer?.cancel();
    _socketRefreshThrottle?.cancel();
    super.dispose();
  }
}
