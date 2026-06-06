/// Message model used by chat APIs and real-time socket updates.
class MessageModel {
  final String id;
  final String chatId;
  final String sender;
  final String receiver;
  final String content;
  final List<dynamic> assets;
  final bool seen;
  final dynamic seenAt;
  final dynamic createdAt;
  final String type;
  final String? currentUserId;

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

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    var createdAtValue = json['createdAt'];
    if (createdAtValue is DateTime) {
      createdAtValue = createdAtValue.toIso8601String();
    } else if (createdAtValue == null) {
      createdAtValue = DateTime.now().toIso8601String();
    }

    var seenAtValue = json['seenAt'];
    if (seenAtValue is DateTime) {
      seenAtValue = seenAtValue.toIso8601String();
    }

    final currentUserId = json['currentUserId'] ?? '';
    final messageType = json['sender'] == currentUserId ? 'source' : 'target';

    return MessageModel(
      id: json['_id'] ?? json['id'] ?? '',
      chatId: json['chatId'] ?? '',
      sender: json['sender'] ?? '',
      receiver: json['receiver'] ?? '',
      content: json['content'] ?? '',
      assets: json['assets'] ?? [],
      seen: json['seen'] ?? false,
      seenAt: seenAtValue,
      createdAt: createdAtValue,
      type: messageType,
      currentUserId: currentUserId,
    );
  }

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

  String get formattedTime {
    try {
      if (createdAt is DateTime) {
        final dateTime = createdAt as DateTime;
        return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
      } else if (createdAt is String) {
        final dateTime = DateTime.parse(createdAt);
        return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
      }
      return '';
    } catch (_) {
      return createdAt.toString();
    }
  }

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

  String get message => content;
  String get time => formattedTime;
}
