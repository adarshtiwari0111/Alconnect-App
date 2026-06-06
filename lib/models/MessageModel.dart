import 'package:alconnect/features/chat/utils/business_interest_reply_message.dart';
import 'package:intl/intl.dart';

/// Message model used by chat APIs and real-time socket updates.
class MessageModel {
  final String id;
  final String chatId;
  final String sender;
  final String receiver;
  final String content;
  final List<dynamic> assets;
  final bool seen;
  final dynamic seenAt; // Can be String, DateTime, or null
  final dynamic createdAt; // Can be String or DateTime
  final String type; // For backward compatibility: "source" or "target"
  final String? currentUserId; // Added to track the current user

  MessageModel({
    required this.id,
    required this.chatId,
    required this.sender,
    required this.receiver,
    required this.content,
    this.assets = const [],
    this.seen = false,
    this.seenAt,
    required this.createdAt,
    required this.type,
    this.currentUserId,
  });

  // Constructor for backward compatibility
  MessageModel.legacy(this.type, this.content, dynamic time)
      : id = '',
        chatId = '',
        sender = '',
        receiver = '',
        assets = [],
        seen = false,
        seenAt = null,
        createdAt = time is DateTime ? time.toIso8601String() : (time ?? ''),
        currentUserId = null;

  // Factory constructor to create a MessageModel from JSON
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    // Handle createdAt which could be a DateTime or String
    var createdAtValue = json['createdAt'];
    if (createdAtValue is DateTime) {
      createdAtValue = createdAtValue.toIso8601String();
    } else {
      createdAtValue ??= DateTime.now().toIso8601String();
    }

    // Handle seenAt which could be a DateTime, String, or null
    var seenAtValue = json['seenAt'];
    if (seenAtValue is DateTime) {
      seenAtValue = seenAtValue.toIso8601String();
    }

    // Determine message type (source = sent by current user, target = received)
    final currentUserId = json['currentUserId'] ?? '';
    final senderId = (json['sender'] ?? json['senderId'] ?? '').toString();
    final receiverId = (json['receiver'] ?? json['receiverId'] ?? '').toString();
    final messageType = senderId == currentUserId ? 'source' : 'target';

    final messageContent = (
      json['content'] ??
      json['message'] ??
      json['text'] ??
      json['body'] ??
      ''
    ).toString();

    final receipts = json['readReceipts'];
    var seen = json['seen'] == true;
    if (!seen && receipts is List && currentUserId.toString().isNotEmpty) {
      seen = senderId == currentUserId ||
          receipts.any((r) {
            if (r is! Map) return false;
            return (r['userId'] ?? '').toString() == currentUserId;
          });
    }
    if (seen && seenAtValue == null && receipts is List) {
      for (final r in receipts) {
        if (r is Map && (r['userId'] ?? '').toString() == currentUserId) {
          seenAtValue = r['readAt'];
          break;
        }
      }
    }

    return MessageModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      chatId: (json['chatId'] ?? json['chat'] ?? '').toString(),
      sender: senderId,
      receiver: receiverId,
      content: messageContent,
      assets: json['assets'] ?? [],
      seen: seen,
      seenAt: seenAtValue,
      createdAt: createdAtValue,
      type: messageType,
      currentUserId: currentUserId,
    );
  }

  // Convert MessageModel to JSON
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'chatId': chatId,
      'sender': sender,
      'receiver': receiver,
      'content': content,
      'assets': assets,
      'seen': seen,
      'seenAt':
          seenAt is DateTime ? (seenAt as DateTime).toIso8601String() : seenAt,
      'createdAt': createdAt is DateTime
          ? (createdAt as DateTime).toIso8601String()
          : createdAt,
    };
  }

  // Format the time for display (always local time, 12-hour with AM/PM)
  String get formattedTime {
    try {
      DateTime? dateTime;
      if (createdAt is DateTime) {
        dateTime = (createdAt as DateTime).toLocal();
      } else if (createdAt is String && createdAt.isNotEmpty) {
        dateTime = DateTime.parse(createdAt).toLocal();
      }
      if (dateTime == null) return '';
      return DateFormat('h:mm a').format(dateTime);
    } catch (e) {
      return createdAt.toString();
    }
  }

  // Get formatted creation time
  String getFormattedCreatedAt() {
    if (createdAt is DateTime) {
      return (createdAt as DateTime).toIso8601String();
    } else if (createdAt is String && createdAt.isNotEmpty) {
      return createdAt;
    }
    return '';
  }

  MessageModel copyWith({
    String? id,
    String? chatId,
    String? sender,
    String? receiver,
    String? content,
    List<String>? assets,
    bool? seen,
    String? seenAt,
    DateTime? createdAt,
    String? type,
    String? currentUserId,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      sender: sender ?? this.sender,
      receiver: receiver ?? this.receiver,
      content: content ?? this.content,
      assets: assets ?? this.assets,
      seen: seen ?? this.seen,
      seenAt: seenAt ?? this.seenAt,
      createdAt: createdAt ?? this.createdAt,
      type: type ?? this.type,
      currentUserId: currentUserId ?? this.currentUserId,
    );
  }

  /// Parsed when [content] is a business-interest reply payload.
  BusinessInterestReplyPayload? get businessInterestReply =>
      BusinessInterestReplyPayload.tryParse(content);

  bool get isBusinessInterestReply => businessInterestReply != null;

  /// Text shown in a normal bubble (not used for interest-reply cards).
  String get displayContent {
    final reply = businessInterestReply;
    if (reply == null) return content;
    return reply.hasReplyText ? reply.text : '';
  }

  // For backward compatibility
  String get message => displayContent.isNotEmpty ? displayContent : content;
  String get time => formattedTime;
}
