import 'message_model.dart';

/// Chat room model supporting both direct and group conversations.
class ChatModel {
  final String id;
  final List<String> participants;
  final String? lastMessageId;
  final MessageModel? lastMessage;
  final dynamic createdAt;
  final dynamic updatedAt;
  final int unreadCount;
  final bool isGroup;
  final String? chatName;
  final String? createdBy;
  final String chatType;
  final String? otherUserId;
  final String? otherUserName;
  final String? otherUserPhoto;
  final String? otherUserHeadline;
  final List<Map<String, dynamic>>? participantsInfo;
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

  factory ChatModel.fromJson(Map<String, dynamic> json, String currentUserId) {
    final bool isGroupChat =
        json['isGroup'] == true || json['chatType'] == 'group';
    var createdAtValue = json['createdAt'] ?? '';
    var updatedAtValue = json['updatedAt'] ?? '';

    if (createdAtValue is DateTime) {
      createdAtValue = createdAtValue.toIso8601String();
    }

    if (updatedAtValue is DateTime) {
      updatedAtValue = updatedAtValue.toIso8601String();
    }

    MessageModel? lastMessageObj;
    if (json['lastMessage'] != null) {
      if (json['lastMessage'] is Map) {
        lastMessageObj = MessageModel.fromJson(
            {...json['lastMessage'], 'currentUserId': currentUserId});
      } else if (json['lastMessage'] is MessageModel) {
        lastMessageObj = json['lastMessage'];
      }
    }

    final List<String> participantsList =
        List<String>.from(json['participants'] ?? []);

    if (!isGroupChat) {
      final String otherUserId = participantsList.firstWhere(
        (id) => id != currentUserId,
        orElse: () => '',
      );
      final otherUser = json['otherUser'] ?? {};

      return ChatModel(
        id: json['_id'] ?? json['id'] ?? '',
        participants: participantsList,
        lastMessageId: json['lastMessage']?['_id'] ??
            (json['lastMessage'] is String ? json['lastMessage'] : null),
        lastMessage: lastMessageObj,
        createdAt: createdAtValue,
        updatedAt: updatedAtValue,
        unreadCount: json['unreadCount'] ?? 0,
        isGroup: false,
        chatName: null,
        createdBy: json['createdBy'],
        chatType: 'direct',
        otherUserId: otherUser['userId'] ?? otherUserId,
        otherUserName: otherUser['name'] ?? 'Unknown User',
        otherUserPhoto: otherUser['photoURL'] ?? '',
        otherUserHeadline: otherUser['headline'] ?? '',
      );
    }

    List<Map<String, dynamic>> participantsInfo = [];
    if (json['participants'] is List &&
        json['participants'].isNotEmpty &&
        json['participants'][0] is Map) {
      participantsInfo = List<Map<String, dynamic>>.from(json['participants']);
    }

    return ChatModel(
      id: json['_id'] ?? json['id'] ?? '',
      participants: participantsList,
      lastMessageId: json['lastMessage']?['_id'] ??
          (json['lastMessage'] is String ? json['lastMessage'] : null),
      lastMessage: lastMessageObj,
      createdAt: createdAtValue,
      updatedAt: updatedAtValue,
      unreadCount: json['unreadCount'] ?? 0,
      isGroup: true,
      chatName: json['chatName'] ?? 'Group Chat',
      createdBy: json['createdBy'],
      chatType: 'group',
      participantsInfo: participantsInfo,
    );
  }

  Map<String, dynamic> toJson() {
    final data = {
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

  String getFormattedCreatedAt() {
    if (createdAt is DateTime) {
      return (createdAt as DateTime).toIso8601String();
    } else if (createdAt is String && createdAt.isNotEmpty) {
      return createdAt;
    }
    return '';
  }

  String getFormattedUpdatedAt() {
    if (updatedAt is DateTime) {
      return (updatedAt as DateTime).toIso8601String();
    } else if (updatedAt is String && updatedAt.isNotEmpty) {
      return updatedAt;
    }
    return '';
  }

  String getDisplayName() {
    if (isGroup) {
      return chatName ?? 'Group Chat';
    }
    return otherUserName ?? 'Unknown User';
  }

  String getDisplayImage() {
    if (isGroup) {
      return '';
    }
    return otherUserPhoto ?? '';
  }

  int? get legacyIntId => int.tryParse(id) ?? legacyId;
}
