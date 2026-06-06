import 'dart:async';

import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/features/chat/data/services/ChatService.dart';
import 'package:alconnect/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:alconnect/models/ChatModel.dart';
import 'package:alconnect/models/MessageModel.dart';
import 'package:alconnect/services/SocketService.dart';
import 'package:alconnect/services/ChatDatabase.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatScreenProvider extends ChangeNotifier {
  ChatScreenProvider({
    required ChatService chatService,
    required SocketService socketService,
    required ITokenService tokenService,
    required ChatModel chat,
    String? initialMessage,
  })  : _chatService = chatService,
        _socketService = socketService,
        _tokenService = tokenService,
        _chat = chat {
    if (initialMessage != null && initialMessage.trim().isNotEmpty) {
      messageController.text = initialMessage;
    }
  }

  final ChatService _chatService;
  final SocketService _socketService;
  final ITokenService _tokenService;
  final ChatModel _chat;
  final ChatDatabase _chatDatabase = ChatDatabase();

  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final FocusNode focusNode = FocusNode();

  String? _currentUserId;
  List<MessageModel> _messages = const [];
  bool _isLoading = true;
  bool _isTyping = false;
  bool _isSending = false;

  StreamSubscription<MessageModel>? _messageSub;
  StreamSubscription<Map<String, dynamic>>? _typingSub;
  StreamSubscription<Map<String, dynamic>>? _seenSub;
  Timer? _liveSyncTimer;
  Timer? _typingDebounceTimer; // Debounce rapid typing events

  List<MessageModel> get messages => _messages;
  String? get currentUserId => _currentUserId;
  bool get isLoading => _isLoading;
  bool get isTyping => _isTyping;
  bool get isSending => _isSending;

  Future<void> initialize() async {
    _currentUserId = await _tokenService.getUserId();

    if (_currentUserId == null) {
      _isLoading = false;
      notifyListeners();
      Get.back();
      return;
    }

    // Load from local DB first for instant display (WhatsApp-like behavior)
    await _loadMessagesFromLocalDB();

    await _socketService.connect();
    _socketService.joinChat(_chat.id);

    await _loadMessages();
    _clearMessageNotificationsForThisChat();
    _listenToSocket();
    _startLiveSync();

    _isLoading = false;
    notifyListeners();
  }

  /// Load messages from local SQLite database for instant display
  Future<void> _loadMessagesFromLocalDB() async {
    try {
      final cachedMessages = await _chatDatabase.getMessagesForChat(_chat.id, limit: 50);
      _messages = cachedMessages;
      debugPrint('ChatScreenProvider._loadMessagesFromLocalDB: loaded ${cachedMessages.length} messages from cache');
      notifyListeners();
    } catch (error) {
      debugPrint('Error loading messages from local DB: $error');
    }
  }

  Future<void> _loadMessages() async {
    final messages = await _chatService.getChatMessages(_chat.id);
    
    // Save to local database for offline access (WhatsApp-like behavior)
    unawaited(_chatDatabase.saveMessages(messages));

    _messages = messages;
    _markIncomingAsSeen(messages);
    notifyListeners();
    _scrollToBottom();
  }

  void _startLiveSync() {
    _liveSyncTimer?.cancel();
    _liveSyncTimer = Timer.periodic(const Duration(seconds: 20), (_) async {
      try {
        final latest = await _chatService.getChatMessages(_chat.id);
        if (_sameMessageSnapshot(_messages, latest)) return;

        // Save to local database
        unawaited(_chatDatabase.saveMessages(latest));

        _messages = latest;
        _markIncomingAsSeen(latest);
        notifyListeners();
        _scrollToBottom();
      } catch (_) {
        // Ignore transient failures; next tick will retry.
      }
    });
  }

  bool _sameMessageSnapshot(List<MessageModel> current, List<MessageModel> next) {
    if (identical(current, next)) return true;
    if (current.length != next.length) return false;
    if (current.isEmpty && next.isEmpty) return true;

    final currentLast = current.last;
    final nextLast = next.last;
    return currentLast.id == nextLast.id &&
        currentLast.content == nextLast.content &&
        currentLast.seen == nextLast.seen;
  }

  void _listenToSocket() {
    _messageSub = _socketService.onMessage.listen((message) {
      if (message.chatId != _chat.id) return;
      if (_messages.any((m) => m.id == message.id)) return;

      _messages = [..._messages, message];
      // Save message to local database
      unawaited(_chatDatabase.saveMessage(message));
      
      _markIncomingAsSeen(_messages);
      notifyListeners();
      _scrollToBottom();
    });

    _typingSub = _socketService.onTyping.listen((data) {
      if (data['chatId'] == _chat.id && data['userId'] != _currentUserId) {
        _isTyping = data['isTyping'] == true;
        notifyListeners();
      }
    });

    _seenSub = _socketService.onSeen.listen((data) {
      if (data['chatId'] != _chat.id) return;

      final seenIds = List<String>.from(data['messageIds'] ?? const <String>[]);
      final nextMessages = _messages.map((message) {
        if (!seenIds.contains(message.id)) return message;
        return message.copyWith(seen: true);
      }).toList();

      _messages = nextMessages;
      // Update seen status in local database
      unawaited(_chatDatabase.markMessagesAsSeen(_chat.id, seenIds));
      
      notifyListeners();
    });
  }

  Future<void> sendMessage() async {
    final content = messageController.text.trim();
    if (content.isEmpty || _currentUserId == null) return;

    messageController.clear();
    _isSending = true;
    notifyListeners();

    final optimistic = MessageModel(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      chatId: _chat.id,
      sender: _currentUserId!,
      receiver: _chat.otherUserId ?? '',
      content: content,
      assets: const [],
      seen: false,
      createdAt: DateTime.now(),
      type: 'source',
    );

    _messages = [..._messages, optimistic];
    notifyListeners();
    _scrollToBottom();

    final message = await _chatService.sendMessage(
      chatId: _chat.id,
      content: content,
      receiverId: _chat.otherUserId ?? '',
      isGroup: _chat.isGroup,
    );

    if (message != null) {
      final withoutOptimistic = _messages.where((m) => m.id != optimistic.id).toList();
      _messages = [...withoutOptimistic, message];
      // Save sent message to local database
      unawaited(_chatDatabase.saveMessage(message));
      
      notifyListeners();
      _scrollToBottom();
    } else {
      // API call succeeded but body shape may vary; sync from server to prevent stale UI.
      try {
        final latest = await _chatService.getChatMessages(_chat.id);
        // Save all synced messages to local database
        unawaited(_chatDatabase.saveMessages(latest));
        
        _messages = latest;
        notifyListeners();
        _scrollToBottom();
      } catch (_) {}
    }

    _isSending = false;
    notifyListeners();
  }

  void handleTyping(String text) {
    final isTyping = text.trim().isNotEmpty;
    
    // Debounce: only send typing event every 500ms to avoid spam
    _typingDebounceTimer?.cancel();
    _typingDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      _socketService.sendTyping(
        chatId: _chat.id,
        isTyping: isTyping,
      );
    });

    // When user stops typing for 2 seconds, send isTyping=false
    if (!isTyping) {
      _typingDebounceTimer?.cancel();
      _socketService.sendTyping(chatId: _chat.id, isTyping: false);
    }
  }

  void _clearMessageNotificationsForThisChat() {
    if (!Get.isRegistered<NotificationController>()) return;
    Get.find<NotificationController>().removeMessageNotificationsForChat(_chat.id);
  }

  void _markIncomingAsSeen(List<MessageModel> messages) {
    final me = _currentUserId;
    if (me == null || messages.isEmpty) return;

    final unreadIncomingIds = messages
        .where((m) => m.sender != me && !m.seen)
        .map((m) => m.id)
        .where((id) => id.trim().isNotEmpty && !id.startsWith('local_'))
        .toList();

    if (unreadIncomingIds.isEmpty) return;

    _socketService.markMessagesSeen(
      chatId: _chat.id,
      messageIds: unreadIncomingIds,
    );

    unawaited(_chatService.markMessagesSeen(chatId: _chat.id));

    _messages = messages
        .map((m) => unreadIncomingIds.contains(m.id) ? m.copyWith(seen: true) : m)
        .toList();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _messageSub?.cancel();
    _typingSub?.cancel();
    _seenSub?.cancel();
    _liveSyncTimer?.cancel();
    _typingDebounceTimer?.cancel();

    _socketService.leaveChat(_chat.id);

    messageController.dispose();
    scrollController.dispose();
    focusNode.dispose();
    super.dispose();
  }
}
