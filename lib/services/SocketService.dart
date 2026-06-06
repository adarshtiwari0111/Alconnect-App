import 'dart:async';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:alconnect/models/MessageModel.dart';
import 'package:alconnect/core/constants/api_constants.dart';

/// Realtime socket manager for chat events, typing, seen updates, and presence.
class SocketService {
  SocketService({required ITokenService tokenService})
      : _tokenService = tokenService;

  IO.Socket? _socket;
  final ITokenService _tokenService;

  static const List<String> _messageEvents = [
    "chat:new_message",
    "chat:message",
    "message:new",
  ];

  static const List<String> _typingEvents = [
    "chat:typing",
    "message:typing",
  ];

  static const List<String> _seenEvents = [
    "chat:seen",
    "message:seen",
  ];

  static const List<String> _userStatusEvents = [
    "user:status",
    "user:presence",
  ];

  final StreamController<MessageModel> _messageController =
      StreamController<MessageModel>.broadcast();

  final StreamController<Map<String, dynamic>> _typingController =
      StreamController<Map<String, dynamic>>.broadcast();

  final StreamController<Map<String, dynamic>> _seenController =
      StreamController<Map<String, dynamic>>.broadcast();

  final StreamController<Map<String, dynamic>> _userStatusController =
      StreamController<Map<String, dynamic>>.broadcast();

  /// Streams for UI
  Stream<MessageModel> get onMessage => _messageController.stream;
  Stream<Map<String, dynamic>> get onTyping => _typingController.stream;
  Stream<Map<String, dynamic>> get onSeen => _seenController.stream;
  Stream<Map<String, dynamic>> get onUserStatus => _userStatusController.stream;

  /// Connect socket
  Future<void> connect() async {
    if (_socket != null && _socket!.connected) return;

    final token = await _tokenService.getAccessToken();
    if (token == null) return;

    final endpoint = _buildSocketEndpoint();
    final sanitizedEndpoint = endpoint.replaceFirst(RegExp(r':0(?=/|$)'), '');
    final normalizedToken = _normalizeToken(token);
    final options = <String, dynamic>{
      'transports': ['websocket'],
      'path': '/socket.io',
      'auth': {'token': normalizedToken},
      'extraHeaders': {'Authorization': 'Bearer $normalizedToken'},
      'timeout': 20000,
      'autoConnect': false,
      'reconnection': true,
      'reconnectionAttempts': 5,
      'reconnectionDelay': 1000,
      'forceNew': true,
    };

    if (kDebugMode) {
      debugPrint('Socket connect attempt: $sanitizedEndpoint (websocket)');
      debugPrint('Socket baseUrl: ${ApiConstants.baseUrl}');
      debugPrint('Socket API_HOST: ${ApiConstants.ip}');
    }

    _socket = IO.io(sanitizedEndpoint, options);

    _socket!.connect();

    _socket!.onConnect((_) {
      if (kDebugMode) debugPrint("✅ Socket connected: $sanitizedEndpoint");
    });

    _socket!.onDisconnect((_) {
      if (kDebugMode) debugPrint("⚠️ Socket disconnected");
    });

    _socket!.onConnectError((data) {
      if (kDebugMode) debugPrint("❌ Socket connect error: $data");
    });

    /// =============================
    /// Chat Events
    /// =============================

    for (final event in _messageEvents) {
      _socket!.on(event, (data) {
        final payload = _normalizePayload(data);
        if (payload != null) {
          _messageController.add(MessageModel.fromJson(payload));
        }
      });
    }

    for (final event in _typingEvents) {
      _socket!.on(event, (data) {
        final payload = _normalizePayload(data);
        if (payload != null) {
          _typingController.add(payload);
        }
      });
    }

    for (final event in _seenEvents) {
      _socket!.on(event, (data) {
        final payload = _normalizePayload(data);
        if (payload != null) {
          _seenController.add(payload);
        }
      });
    }

    /// =============================
    /// User Status
    /// =============================

    for (final event in _userStatusEvents) {
      _socket!.on(event, (data) {
        final payload = _normalizePayload(data);
        if (payload != null) {
          _userStatusController.add(payload);
        }
      });
    }

    // Receive the full list of already-online users on initial connect.
    // Fan out individual status events so InboxProvider can populate the map.
    _socket!.on('user:online_list', (data) {
      final payload = _normalizePayload(data);
      if (payload == null) return;
      final ids = payload['onlineUserIds'];
      if (ids is! List) return;
      for (final id in ids) {
        if (id is String && id.isNotEmpty) {
          _userStatusController.add({'userId': id, 'status': 'online'});
        }
      }
    });
  }

  String _normalizeToken(String token) {
    const bearerPrefix = 'Bearer ';
    if (token.startsWith(bearerPrefix)) {
      return token.substring(bearerPrefix.length);
    }
    return token;
  }

  String _buildSocketEndpoint() {
    final apiUri = Uri.parse(ApiConstants.baseUrl);
    final scheme = apiUri.scheme.isEmpty ? 'http' : apiUri.scheme;
    String host = apiUri.host.isEmpty ? ApiConstants.ip : apiUri.host;

    int? port;

    if (apiUri.hasPort && apiUri.port > 0) {
      port = apiUri.port;
    }

    // If API_HOST is provided as host:port, parse and sanitize it here.
    if ((host.contains(':') || host.contains('/')) && !host.startsWith('[')) {
      final hostUri = Uri.tryParse('$scheme://$host');
      if (hostUri != null && hostUri.host.isNotEmpty) {
        host = hostUri.host;
        if (hostUri.hasPort && hostUri.port > 0) {
          port = hostUri.port;
        }
      }
    }

    // Never emit invalid ports like :0.
    if (port != null && port <= 0) {
      port = null;
    }

    final isDefaultHttpPort = scheme == 'http' && port == 80;
    final isDefaultHttpsPort = scheme == 'https' && port == 443;

    if (port == null || isDefaultHttpPort || isDefaultHttpsPort) {
      return '$scheme://$host';
    }

    return '$scheme://$host:$port';
  }

  Map<String, dynamic>? _normalizePayload(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data['data'] is Map<String, dynamic>) {
        return data['data'] as Map<String, dynamic>;
      }
      return data;
    }

    if (data is Map) {
      final mapData = Map<String, dynamic>.from(data);
      if (mapData['data'] is Map) {
        return Map<String, dynamic>.from(mapData['data'] as Map);
      }
      return mapData;
    }

    return null;
  }

  /// Join chat room
  void joinChat(String chatId) {
    if (_socket?.connected != true) return;
    _socket!.emit("chat:join", chatId);
  }

  /// Leave chat room
  void leaveChat(String chatId) {
    if (_socket?.connected != true) return;
    _socket!.emit("chat:leave", chatId);
  }

  /// Send message
  void sendMessage({
    required String chatId,
    required String receiver,
    required String content,
    List<String> assets = const [],
  }) {
    if (_socket?.connected != true) return;

    _socket!.emit("chat:new_message", {
      "chatId": chatId,
      "receiver": receiver,
      "content": content,
      "assets": assets,
    });
  }

  /// Typing indicator
  void sendTyping({
    required String chatId,
    required bool isTyping,
  }) {
    if (_socket?.connected != true) return;

    _socket!.emit("chat:typing", {
      "chatId": chatId,
      "isTyping": isTyping,
    });
  }

  /// Mark messages seen
  void markMessagesSeen({
    required String chatId,
    required List<String> messageIds,
  }) {
    if (_socket?.connected != true) return;

    _socket!.emit("chat:seen", {
      "chatId": chatId,
      "messageIds": messageIds,
    });
  }

  /// Disconnect socket
  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  /// Dispose streams
  void dispose() {
    disconnect();
    _messageController.close();
    _typingController.close();
    _seenController.close();
    _userStatusController.close();
  }
}
