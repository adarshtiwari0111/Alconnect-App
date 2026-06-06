import 'MessageModel.dart';

/// Chat room model supporting both direct and group conversations.
class ChatModel {
  final String id;
  final List<String> participants;
  final String? lastMessageId;
  final MessageModel? lastMessage;
  final dynamic createdAt; // Can be String or DateTime
  final dynamic updatedAt; // Can be String or DateTime
  final int unreadCount;
  final bool isGroup;
  final String? chatName;
  final String? createdBy;
  final String chatType; // 'direct' or 'group'

  // For direct chats: info about the other participant
  final String? otherUserId;
  final String? otherUserName;
  final String? otherUserPhoto;
  final String? otherUserHeadline;

  // For group chats: info about all participants
  final List<Map<String, dynamic>>? participantsInfo;

  // Legacy fields for backward compatibility
  String? name;
  String? icon;
  String? time;
  String? currentMessage;
  String? status;
  bool? select = false;
  int? legacyId;

  ChatModel({
    required this.id,
    required this.participants,
    this.lastMessageId,
    this.lastMessage,
    required this.createdAt,
    required this.updatedAt,
    this.unreadCount = 0,
    this.isGroup = false,
    this.chatName,
    this.createdBy,
    this.chatType = 'direct',
    this.otherUserId,
    this.otherUserName,
    this.otherUserPhoto,
    this.otherUserHeadline,
    this.participantsInfo,
  });

  // Legacy constructors for backward compatibility
  ChatModel.name(
      this.name,
      this.status,
      this.lastMessageId,
      this.lastMessage,
      this.otherUserId,
      this.otherUserName,
      this.otherUserPhoto,
      this.otherUserHeadline)
      : id = '',
        participants = [],
        createdAt = '',
        updatedAt = '',
        unreadCount = 0,
        isGroup = false,
        chatName = null,
        createdBy = null,
        chatType = 'direct',
        participantsInfo = null;

  ChatModel.legacy(
      this.name,
      this.icon,
      bool? isGroupChat,
      this.time,
      this.currentMessage,
      this.status,
      this.legacyId,
      this.lastMessageId,
      this.lastMessage,
      this.otherUserId,
      this.otherUserName,
      this.otherUserPhoto,
      this.otherUserHeadline)
      : id = legacyId?.toString() ?? '',
        participants = [],
        createdAt = '',
        updatedAt = '',
        unreadCount = 0,
        isGroup = isGroupChat ?? false,
        chatName = null,
        createdBy = null,
        chatType = isGroupChat == true ? 'group' : 'direct',
        participantsInfo = null;

  // Factory constructor to create a ChatModel from JSON
  factory ChatModel.fromJson(Map<String, dynamic> json, String currentUserId) {
    // Determine if this is a group chat (Prisma uses `type`; legacy uses isGroup/chatType)
    final typeField = (json['type'] ?? json['chatType'] ?? '').toString().toLowerCase();
    final bool isGroupChat =
        json['isGroup'] == true || typeField == 'group' || json['chatType'] == 'group';

    // Format createdAt and updatedAt
    var createdAtValue = json['createdAt'] ?? '';
    var updatedAtValue = json['updatedAt'] ?? '';

    // If createdAt/updatedAt is a DateTime, convert to ISO string
    if (createdAtValue is DateTime) {
      createdAtValue = createdAtValue.toIso8601String();
    }

    if (updatedAtValue is DateTime) {
      updatedAtValue = updatedAtValue.toIso8601String();
    }

    // Handle lastMessage which could be a Map or an object.
    // Some backend responses expose latest message under alternate keys.
    final dynamic rawLastMessage = json['lastMessage'] ??
        json['latestMessage'] ??
        json['recentMessage'] ??
        json['lastMsg'];

    MessageModel? lastMessageObj;
    if (rawLastMessage != null) {
      if (rawLastMessage is Map) {
        lastMessageObj = MessageModel.fromJson(
            {...Map<String, dynamic>.from(rawLastMessage), 'currentUserId': currentUserId});
      } else if (rawLastMessage is MessageModel) {
        lastMessageObj = rawLastMessage;
      }
    }

    final String previewFromPayload = (
      json['lastMessageText'] ??
      json['lastMessageContent'] ??
      json['latestMessageText'] ??
      json['currentMessage'] ??
      json['messagePreview'] ??
      (rawLastMessage is Map ? rawLastMessage['content'] : null) ??
      ''
    ).toString();

    String? resolveLastMessageId(dynamic value) {
      if (value is Map) {
        final id = value['_id'] ?? value['id'];
        return id?.toString();
      }
      if (value is String && value.isNotEmpty) return value;
      return null;
    }

    // Normalize backend 'members[]' (Prisma shape) into standard fields.
    // Backend returns: members: [{userId, user: {id, name, photoURL}}, ...]
    // Frontend expected: participants: [string], otherUser: {userId, name, photoURL}
    
    // Safely extract members list
    final List<dynamic> rawMembers = 
        (json['members'] is List ? json['members'] as List : <dynamic>[]);

    // Build participants list from 'participants' field OR from 'members[].userId'
    List<String> participantsList = <String>[];
    
    if (json['participants'] is List) {
      // Participants explicitly provided
      final rawParts = json['participants'] as List;
      participantsList = rawParts
          .map((p) {
            if (p is String) return p;
            if (p is Map) return (p['_id'] ?? p['id'] ?? p['userId'] ?? '').toString();
            return p.toString();
          })
          .where((id) => id.isNotEmpty)
          .toList();
    } else if (rawMembers.isNotEmpty) {
      // Derive from members[] 
      participantsList = rawMembers
          .whereType<Map>()
          .map((m) => (m['userId'] ?? '').toString())
          .where((id) => id.isNotEmpty)
          .toList();
    }

    // Build otherUser map from 'otherUser' field OR from members[] excluding self
    Map<String, dynamic> _resolveOtherUser() {
      if (json['otherUser'] is Map) return Map<String, dynamic>.from(json['otherUser'] as Map);
      // Derive from members[] — pick the member that isn't the current user
      for (final m in rawMembers) {
        if (m is! Map) continue;
        final memberId = (m['userId'] ?? '').toString();
        if (memberId.isNotEmpty && memberId != currentUserId) {
          final user = m['user'];
          if (user is Map) {
            return {
              'userId': user['id'] ?? memberId,
              'name': user['name'] ?? '',
              'photoURL': user['photoURL'] ?? '',
              'headline': user['headline'] ?? '',
            };
          }
          return {'userId': memberId};
        }
      }
      return {};
    }

    // For direct chats
    if (!isGroupChat) {
      final String otherUserId = participantsList.firstWhere(
        (id) => id != currentUserId,
        orElse: () => '',
      );

      final otherUser = _resolveOtherUser();

      final chat = ChatModel(
        id: (json['_id'] ?? json['id'] ?? '').toString(),
        participants: participantsList,
        lastMessageId: resolveLastMessageId(rawLastMessage),
        lastMessage: lastMessageObj,
        createdAt: createdAtValue,
        updatedAt: updatedAtValue,
        unreadCount: json['unreadCount'] ?? 0,
        isGroup: false,
        chatName: null,
        createdBy: json['createdBy']?.toString(),
        chatType: 'direct',
        otherUserId: (otherUser['userId'] ?? otherUserId).toString(),
        otherUserName: (otherUser['name']?.toString().isNotEmpty == true
            ? otherUser['name'] : null) ?? 'Unknown User',
        otherUserPhoto: otherUser['photoURL']?.toString() ?? '',
        otherUserHeadline: otherUser['headline']?.toString() ?? '',
      );
      chat.currentMessage = previewFromPayload;
      return chat;
    }
    // For group chats
    else {
      // Get participants info
      List<Map<String, dynamic>> participantsInfo = [];

      if (json['participants'] is List &&
          json['participants'].isNotEmpty &&
          json['participants'][0] is Map) {
        participantsInfo =
            List<Map<String, dynamic>>.from(json['participants']);
      } else if (rawMembers.isNotEmpty) {
        participantsInfo = rawMembers
            .whereType<Map>()
            .map((m) => Map<String, dynamic>.from(m))
            .toList();
      }

      final chat = ChatModel(
        id: json['_id'] ?? json['id'] ?? '',
        participants: participantsList,
        lastMessageId: resolveLastMessageId(rawLastMessage),
        lastMessage: lastMessageObj,
        createdAt: createdAtValue,
        updatedAt: updatedAtValue,
        unreadCount: json['unreadCount'] ?? 0,
        isGroup: true,
        chatName: json['groupName'] ?? json['chatName'] ?? 'Group Chat',
        createdBy: json['createdBy'],
        chatType: 'group',
        participantsInfo: participantsInfo,
      );
      chat.currentMessage = previewFromPayload;
      return chat;
    }
  }

  // Convert ChatModel to JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      '_id': id,
      'participants': participants,
      'lastMessage': lastMessageId,
      'createdAt': createdAt is DateTime
          ? (createdAt as DateTime).toIso8601String()
          : createdAt,
      'updatedAt': updatedAt is DateTime
          ? (updatedAt as DateTime).toIso8601String()
          : updatedAt,
      'unreadCount': unreadCount,
      'isGroup': isGroup,
      'chatType': chatType,
    };

    // Add fields specific to the chat type
    if (isGroup) {
      data['chatName'] = chatName;
      if (participantsInfo != null) {
        data['participants'] = participantsInfo;
      }
    } else {
      data['otherUser'] = {
        'userId': otherUserId,
        'name': otherUserName,
        'photoURL': otherUserPhoto,
        'headline': otherUserHeadline,
      };
    }

    return data;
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

  // Get formatted update time
  String getFormattedUpdatedAt() {
    if (updatedAt is DateTime) {
      return (updatedAt as DateTime).toIso8601String();
    } else if (updatedAt is String && updatedAt.isNotEmpty) {
      return updatedAt;
    }
    return '';
  }

  // Get chat display name
  String getDisplayName() {
    if (isGroup) {
      return chatName ?? 'Group Chat';
    } else {
      return otherUserName ?? 'Unknown User';
    }
  }

  // Get chat display image
  String getDisplayImage() {
    if (isGroup) {
      return ''; // Group chat placeholder image could be added here
    } else {
      return otherUserPhoto ?? '';
    }
  }

  ChatModel copyWith({
    String? id,
    List<String>? participants,
    String? lastMessageId,
    MessageModel? lastMessage,
    dynamic createdAt,
    dynamic updatedAt,
    int? unreadCount,
    bool? isGroup,
    String? chatName,
    String? createdBy,
    String? chatType,
    String? otherUserId,
    String? otherUserName,
    String? otherUserPhoto,
    String? otherUserHeadline,
    List<Map<String, dynamic>>? participantsInfo,
  }) {
    final next = ChatModel(
      id: id ?? this.id,
      participants: participants ?? this.participants,
      lastMessageId: lastMessageId ?? this.lastMessageId,
      lastMessage: lastMessage ?? this.lastMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      unreadCount: unreadCount ?? this.unreadCount,
      isGroup: isGroup ?? this.isGroup,
      chatName: chatName ?? this.chatName,
      createdBy: createdBy ?? this.createdBy,
      chatType: chatType ?? this.chatType,
      otherUserId: otherUserId ?? this.otherUserId,
      otherUserName: otherUserName ?? this.otherUserName,
      otherUserPhoto: otherUserPhoto ?? this.otherUserPhoto,
      otherUserHeadline: otherUserHeadline ?? this.otherUserHeadline,
      participantsInfo: participantsInfo ?? this.participantsInfo,
    );

    next.name = name;
    next.icon = icon;
    next.time = time;
    next.currentMessage = currentMessage;
    next.status = status;
    next.select = select;
    next.legacyId = legacyId;

    return next;
  }

  // Getters for backward compatibility
  int? get legacyIntId => int.tryParse(id) ?? legacyId;
}
