import 'dart:io';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/network/api_cache_ttls.dart';
import 'package:flutter/foundation.dart';
import 'package:alconnect/models/ChatModel.dart';
import 'package:alconnect/models/MessageModel.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:dio/dio.dart' as dio;
import 'package:http_parser/http_parser.dart';

/// Chat API wrapper for conversations, messages, and media uploads.
class ChatService {
  final ApiService _apiService;
  final ITokenService _tokenService;
  final ITokenRefreshService _tokenRefreshService;

  ChatService({
    required ApiService apiService,
    required ITokenService tokenService,
    required ITokenRefreshService tokenRefreshService,
  })  : _apiService = apiService,
        _tokenService = tokenService,
        _tokenRefreshService = tokenRefreshService;

  /* =========================================================
     SESSION HANDLING
  ========================================================== */

  Future<String?> _getValidUserId() async {
    final isExpired = await _tokenService.isAccessTokenExpired();

    if (isExpired) {
      final refreshed = await _tokenRefreshService.refreshToken();
      if (refreshed == null) return null;
    }

    return await _tokenService.getUserId();
  }

  bool _isSuccessResponse(dio.Response response) {
    return response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300 &&
        response.data != null &&
        response.data['status'] == 'success';
  }

  /* =========================================================
     CREATE / GET CHAT
  ========================================================== */

  Future<ChatModel?> getOrCreateChat(String targetUserId) async {
    try {
      final userId = await _getValidUserId();
      if (userId == null) {
        debugPrint('getOrCreateChat: userId is null — token may be expired');
        return null;
      }

      final response = await _apiService.post(
        '/chat/create',
        {
          'userId': userId,
          'targetUserId': targetUserId,
          'isGroup': false,
        },
      );

      debugPrint('getOrCreateChat HTTP ${response.statusCode}: ${response.data}');

      final statusCode = response.statusCode ?? 0;
      if (statusCode >= 200 && statusCode < 300 && response.data != null) {
        // Backend wraps in data.data; handle both wrapped and unwrapped responses
        final raw = response.data?['data'] ?? response.data;
        debugPrint('getOrCreateChat raw response: $raw');
        if (raw is Map<String, dynamic>) {
          try {
            final chat = ChatModel.fromJson(raw, userId);
            debugPrint('getOrCreateChat: successfully parsed chat id=${chat.id}');
            return chat;
          } catch (parseError, st) {
            debugPrint('getOrCreateChat: parse error: $parseError\n$st');
            rethrow;
          }
        }
        debugPrint('getOrCreateChat: unexpected data type — ${raw.runtimeType}: $raw');
        return null;
      }

      final msg = 'HTTP ${response.statusCode}: ${response.data}';
      debugPrint('getOrCreateChat: non-success response — $msg');
      throw Exception(msg);
    } catch (e, st) {
      debugPrint('getOrCreateChat error: $e\n$st');
      rethrow;
    }
  }

  /* =========================================================
     GET USER CHATS
  ========================================================== */

  Future<List<ChatModel>> getUserChats() async {
    try {
      final userId = await _getValidUserId();
      if (userId == null) {
        debugPrint('getUserChats: userId is null');
        return [];
      }

      final response = await _apiService.get(
        '/chat/user/$userId',
        cacheTtl: ApiCacheTtls.realtime,
      );
      debugPrint('getUserChats HTTP ${response.statusCode}: ${response.data}');

      final statusCode = response.statusCode ?? 0;
      if (statusCode >= 200 && statusCode < 300 && response.data != null) {
        // Backend wraps in data.data; handle both wrapped and unwrapped responses
        final raw = response.data?['data'] ?? response.data;
        if (raw is List) {
          final chats = raw
              .whereType<Map<String, dynamic>>()
              .map((e) => ChatModel.fromJson(e, userId))
              .toList();
          debugPrint('getUserChats: loaded ${chats.length} chats');
          return chats;
        }
      }

      debugPrint('getUserChats: non-success or malformed response');
      return [];
    } catch (e, st) {
      debugPrint('getUserChats error: $e\n$st');
      return [];
    }
  }

  /* =========================================================
     GET TOTAL UNREAD COUNT
     Uses GET /v1/chat/unread/:userId → { count: number }
  ========================================================== */

  Future<int> getUnreadCount({dio.CancelToken? cancelToken}) async {
    try {
      final userId = await _getValidUserId();
      if (userId == null) return 0;

      final response = await _apiService.get(
        '/chat/unread/$userId',
        cacheTtl: ApiCacheTtls.realtime,
        cancelToken: cancelToken,
      );
      final statusCode = response.statusCode ?? 0;
      if (statusCode >= 200 && statusCode < 300 && response.data != null) {
        final data = response.data?['data'] ?? response.data;
        if (data is Map<String, dynamic>) {
          return (data['count'] as num?)?.toInt() ?? 0;
        }
      }
      return 0;
    } catch (e, st) {
      debugPrint('getUnreadCount error: $e\n$st');
      return 0;
    }
  }

  Future<ChatModel?> getChatById(String chatId) async {
    final normalizedChatId = chatId.trim();
    if (normalizedChatId.isEmpty) return null;

    try {
      final chats = await getUserChats();

      for (final chat in chats) {
        if (chat.id == normalizedChatId) {
          return chat;
        }
      }

      return null;
    } catch (e) {
      print("getChatById error: $e");
      return null;
    }
  }

  /* =========================================================
     GET CHAT MESSAGES
  ========================================================== */

  Future<List<MessageModel>> getChatMessages(
    String chatId, {
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final userId = await _getValidUserId();
      if (userId == null) return [];

      final response = await _apiService.get(
        '/chat/messages/$chatId',
        queryParameters: {
          'userId': userId,
          'page': page,
          'limit': limit,
        },
        cacheTtl: ApiCacheTtls.none,
      );

      if (_isSuccessResponse(response)) {
        final payload = response.data?['data'];
        final dynamic rawMessages =
            payload is Map<String, dynamic> ? payload['messages'] : payload;

        if (rawMessages is List) {
          return rawMessages
              .whereType<Map>()
              .map((m) => MessageModel.fromJson({
                    ...Map<String, dynamic>.from(m),
                    'currentUserId': userId,
                  }))
              .toList();
        }

        debugPrint('getChatMessages: unexpected payload shape ${response.data}');
      }

      return [];
    } catch (e, st) {
      debugPrint("getChatMessages error: $e\n$st");
      return [];
    }
  }

  /* =========================================================
     MARK AS SEEN (API FALLBACK)
  ========================================================== */

  /// Marks all unread messages in the chat as read (read receipts on the server).
  Future<bool> markMessagesSeen({
    required String chatId,
    List<String> messageIds = const [],
  }) async {
    final normalizedChatId = chatId.trim();
    if (normalizedChatId.isEmpty) return false;

    try {
      final userId = await _getValidUserId();
      if (userId == null) return false;

      final response = await _apiService.post(
        '/chat/messages/seen',
        {
          'chatId': normalizedChatId,
          if (userId.isNotEmpty) 'userId': userId,
        },
      );

      final code = response.statusCode ?? 0;
      return (code >= 200 && code < 300) || _isSuccessResponse(response);
    } catch (e, st) {
      debugPrint('markMessagesSeen error: $e\n$st');
      return false;
    }
  }

  /* =========================================================
     SEND MESSAGE
  ========================================================== */

  Future<MessageModel?> sendMessage({
    required String chatId,
    required String content,
    String? receiverId,
    bool isGroup = false,
  }) async {
    try {
      final userId = await _getValidUserId();
      if (userId == null) return null;

      final data = {
        'chatId': chatId,
        'senderId': userId,
        'content': content,
        if (!isGroup && receiverId != null) 'receiverId': receiverId,
      };

      final response = await _apiService.post('/chat/message', data);

      if (_isSuccessResponse(response)) {
        return MessageModel.fromJson({
          ...response.data?['data'],
          'currentUserId': userId,
        });
      }

      return null;
    } catch (e) {
      print("sendMessage error: $e");
      return null;
    }
  }

  /* =========================================================
     UPLOAD FILES
  ========================================================== */

  Future<List<String>> uploadAssets(List<File> files) async {
    try {
      final userId = await _getValidUserId();
      if (userId == null) return [];

      final formData = dio.FormData();

      formData.fields.add(MapEntry('userId', userId));

      for (final file in files) {
        final fileName = file.path.split('/').last;

        formData.files.add(
          MapEntry(
            'files',
            await dio.MultipartFile.fromFile(
              file.path,
              filename: fileName,
              contentType: _getMimeType(fileName),
            ),
          ),
        );
      }

      final response = await _apiService.postFormData(
        '/chat/message/assets',
        formData,
      );

      if (_isSuccessResponse(response)) {
        final assets = response.data?['data'] as List;
        return assets.map((a) => a['_id'].toString()).toList();
      }

      return [];
    } catch (e) {
      print("uploadAssets error: $e");
      return [];
    }
  }

  Future<MessageModel?> sendMessageWithAssets({
    required String chatId,
    required String content,
    required List<String> assetIds,
    String? receiverId,
    bool isGroup = false,
  }) async {
    try {
      final userId = await _tokenService.getUserId();
      if (userId == null) return null;

      final response = await _apiService.post(
        '/chat/message/with-assets',
        {
          'chatId': chatId,
          'senderId': userId,
          'content': content,
          'assetIds': assetIds,
        },
      );

      if (_isSuccessResponse(response) || response.statusCode == 201) {
        return MessageModel.fromJson({
          ...response.data?['data'],
          'currentUserId': userId,
        });
      }

      return null;
    } catch (e) {
      print("sendMessageWithAssets error: $e");
      return null;
    }
  }

  /* =========================================================
     MIME TYPE
  ========================================================== */

  MediaType _getMimeType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'mp4':
        return MediaType('video', 'mp4');
      case 'mp3':
        return MediaType('audio', 'mpeg');
      case 'pdf':
        return MediaType('application', 'pdf');
      default:
        return MediaType('application', 'octet-stream');
    }
  }
}
