import 'dart:async';

import 'package:alconnect/features/chat/data/services/ChatService.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/network/cancellable_controller.dart';
import 'package:alconnect/services/SocketService.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// GetX controller that tracks the total number of unread messages across all
/// chats. It uses the dedicated backend endpoint
/// `GET /v1/chat/unread/:userId → { count }` for the authoritative count,
/// and increments optimistically on incoming socket messages so the badge
/// updates in real time without waiting for a network round-trip.
class ChatController extends GetxController with CancellableRequests {
  final ChatService _chatService;
  final SocketService _socketService;
  final ITokenService _tokenService;

  ChatController({
    required ChatService chatService,
    required SocketService socketService,
    required ITokenService tokenService,
  })  : _chatService = chatService,
        _socketService = socketService,
        _tokenService = tokenService;

  /// Total unread message count across all chats.
  final unreadCount = 0.obs;

  String? _currentUserId;
  StreamSubscription<dynamic>? _messageSubscription;
  StreamSubscription<dynamic>? _seenSubscription;
  Timer? _throttle;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    _currentUserId = await _tokenService.getUserId();
    await refreshUnreadCount();
    await _listenToSocket();
  }

  /// Fetches the authoritative unread count from
  /// `GET /v1/chat/unread/:userId`.
  Future<void> refreshUnreadCount() async {
    try {
      final count =
          await _chatService.getUnreadCount(cancelToken: requestCancelToken);
      unreadCount.value = count;
    } catch (e) {
      if (isCancelledError(e)) return;
      debugPrint('ChatController.refreshUnreadCount error: $e');
    }
  }

  Future<void> _listenToSocket() async {
    try {
      await _socketService.connect();

      _messageSubscription = _socketService.onMessage.listen((message) {
        // Optimistic increment for messages from other users so the badge
        // updates instantly. The throttled server refresh will reconcile.
        if (_currentUserId != null && message.sender != _currentUserId) {
          unreadCount.value++;
        }
        _throttledRefresh();
      });

      // When any message is marked seen, re-sync the count from the server.
      _seenSubscription = _socketService.onSeen.listen((_) {
        _throttledRefresh();
      });
    } catch (e) {
      debugPrint('ChatController._listenToSocket error: $e');
    }
  }

  /// Throttles server refreshes to at most once every 3 seconds.
  void _throttledRefresh() {
    if (_throttle != null) return;
    unawaited(refreshUnreadCount());
    _throttle = Timer(const Duration(seconds: 3), () => _throttle = null);
  }

  /// Call this when the user opens a chat room so the badge clears
  /// immediately without waiting for a server round-trip.
  void onChatOpened() {
    refreshUnreadCount();
  }

  @override
  void onClose() {
    _messageSubscription?.cancel();
    _seenSubscription?.cancel();
    _throttle?.cancel();
    super.onClose();
  }
}
