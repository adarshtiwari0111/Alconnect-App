enum ConnectionStatus { none, pending, accepted }

class ConnectionUserModel {
  final String id;
  final String name;
  final String photoUrl;
  final String coverImageUrl;
  final String headline;
  final String company;
  final int mutualConnections;
  final ConnectionStatus connectionStatus;

  const ConnectionUserModel({
    required this.id,
    required this.name,
    required this.photoUrl,
    required this.coverImageUrl,
    required this.headline,
    required this.company,
    required this.mutualConnections,
    required this.connectionStatus,
  });

  factory ConnectionUserModel.fromJson(Map<String, dynamic> json) {
    final user = (json['user'] is Map<String, dynamic>)
        ? json['user'] as Map<String, dynamic>
        : <String, dynamic>{};

    String readString(List<String> keys) {
      for (final key in keys) {
        final value = json[key] ?? user[key];
        if (value is String) {
          final trimmed = value.trim();
          final lower = trimmed.toLowerCase();
          if (trimmed.isNotEmpty &&
              lower != 'nill' &&
              lower != 'null' &&
              lower != 'undefined') {
            return trimmed;
          }
        }
      }
      return '';
    }

    int readInt(List<String> keys) {
      for (final key in keys) {
        final value = json[key] ?? user[key];
        if (value is num) return value.toInt();
        if (value is String) return int.tryParse(value) ?? 0;
      }
      return 0;
    }

    return ConnectionUserModel(
      id: readString(['id', '_id', 'userId']),
      name: readString(['name', 'userName', 'username']),
      photoUrl: readString(['photoURL', 'photoUrl', 'userPhotoUrl', 'avatar']),
      coverImageUrl: readString(['coverImageUrl', 'backgroundImage', 'banner']),
      headline: readString(['headline', 'designation', 'bio']),
      company: readString(['company', 'organization']),
      mutualConnections: readInt(['mutualConnections', 'mutualCount']),
      connectionStatus: ConnectionStatus.values.firstWhere(
        (item) =>
            item.toString().split('.').last ==
            readString(['connectionStatus', 'status', 'requestStatus'])
                .toLowerCase(),
        orElse: () => ConnectionStatus.none,
      ),
    );
  }
}

class ConnectionRequestModel {
  final String id;
  final String senderId;
  final String receiverId;
  final String senderName;
  final String senderPhotoUrl;
  final String senderHeadline;
  final String receiverName;
  final String receiverPhotoUrl;
  final String receiverHeadline;
  final ConnectionStatus status;
  final String message;
  final String direction;
  final DateTime createdAt;

  const ConnectionRequestModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.senderName,
    required this.senderPhotoUrl,
    required this.senderHeadline,
    required this.receiverName,
    required this.receiverPhotoUrl,
    required this.receiverHeadline,
    required this.status,
    required this.message,
    required this.direction,
    required this.createdAt,
  });

  factory ConnectionRequestModel.fromJson(Map<String, dynamic> json) {
    final sender = (json['sender'] is Map<String, dynamic>)
        ? json['sender'] as Map<String, dynamic>
        : <String, dynamic>{};
    final receiver = (json['receiver'] is Map<String, dynamic>)
        ? json['receiver'] as Map<String, dynamic>
        : <String, dynamic>{};
    final user = (json['user'] is Map<String, dynamic>)
        ? json['user'] as Map<String, dynamic>
        : <String, dynamic>{};

    String readString(List<String> keys, [Map<String, dynamic>? source]) {
      for (final key in keys) {
        final value = json[key] ?? source?[key];
        if (value is String) {
          final trimmed = value.trim();
          final lower = trimmed.toLowerCase();
          if (trimmed.isNotEmpty &&
              lower != 'nill' &&
              lower != 'null' &&
              lower != 'undefined') {
            return trimmed;
          }
        }
      }
      return '';
    }

    final createdAtValue = json['createdAt'] ?? json['updatedAt'];

    return ConnectionRequestModel(
      id: readString(['id', '_id', 'requestId']),
      senderId: readString(['senderId'], sender).isEmpty
          ? readString(['userId'], sender)
          : readString(['senderId'], sender),
      receiverId: readString(['receiverId'], receiver).isEmpty
          ? readString(['userId'], receiver)
          : readString(['receiverId'], receiver),
      senderName: readString(['senderName'], sender).isEmpty
          ? readString(['name', 'userName', 'username'], sender)
          : readString(['senderName'], sender),
      senderPhotoUrl: readString(
        ['senderPhotoUrl'],
        sender,
      ).isEmpty
          ? readString(['photoURL', 'photoUrl', 'userPhotoUrl'], sender)
          : readString(['senderPhotoUrl'], sender),
      senderHeadline: readString(['senderHeadline'], sender).isEmpty
          ? readString(['headline', 'designation', 'bio'], sender)
          : readString(['senderHeadline'], sender),
      receiverName: readString(['receiverName'], receiver).isEmpty
          ? readString(['name', 'userName', 'username'], receiver)
          : readString(['receiverName'], receiver),
      receiverPhotoUrl: readString(['receiverPhotoUrl'], receiver).isEmpty
          ? readString(['photoURL', 'photoUrl', 'userPhotoUrl'], receiver)
          : readString(['receiverPhotoUrl'], receiver),
      receiverHeadline: readString(['receiverHeadline'], receiver).isEmpty
          ? readString(['headline', 'designation', 'bio'], receiver)
          : readString(['receiverHeadline'], receiver),
      status: ConnectionStatus.values.firstWhere(
        (item) =>
            item.toString().split('.').last ==
            (readString(['status']).isEmpty
                    ? 'pending'
                    : readString(['status']))
                .toLowerCase(),
        orElse: () => ConnectionStatus.none,
      ),
      message: readString(['message']).isEmpty
          ? readString(['message'], user)
          : readString(['message']),
      direction: readString(['direction']).isEmpty
          ? 'received'
          : readString(['direction']),
      createdAt: createdAtValue is String
          ? DateTime.tryParse(createdAtValue) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class AppNotificationModel {
  final String id;
  final String type;
  final String actorId;
  final String actorName;
  final String actorPhotoUrl;
  final String message;
  final String postImageUrl;
  final String jobId;
  final String requestId;
  final ConnectionStatus requestStatus;
  final bool isRead;
  final DateTime createdAt;

  const AppNotificationModel({
    required this.id,
    required this.type,
    this.actorId = '',
    required this.actorName,
    required this.actorPhotoUrl,
    required this.message,
    required this.postImageUrl,
    this.jobId = '',
    required this.requestId,
    required this.requestStatus,
    this.isRead = false,
    required this.createdAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    final payload = (json['payload'] is Map<String, dynamic>)
        ? json['payload'] as Map<String, dynamic>
        : <String, dynamic>{};
    final actor = (json['actor'] is Map<String, dynamic>)
        ? json['actor'] as Map<String, dynamic>
        : <String, dynamic>{};

    String readString(List<String> keys, [Map<String, dynamic>? extra]) {
      for (final key in keys) {
        for (final source in [
          json,
          payload,
          actor,
          extra ?? <String, dynamic>{}
        ]) {
          final value = source[key];
          if (value is String) {
            final trimmed = value.trim();
            final lower = trimmed.toLowerCase();
            if (trimmed.isNotEmpty &&
                lower != 'nill' &&
                lower != 'null' &&
                lower != 'undefined') {
              return trimmed;
            }
          }
        }
      }
      return '';
    }

    final createdAtValue = json['createdAt'] ?? json['updatedAt'];
    final type = readString(['type', 'notificationType']);
    final payloadData = payload['data'] is Map<String, dynamic>
        ? payload['data'] as Map<String, dynamic>
        : <String, dynamic>{};
    final message = readString(['body', 'title', 'message', 'content', 'text']);

    return AppNotificationModel(
      id: readString(['id', '_id', 'notificationId']),
      type: type.isEmpty ? 'general' : type,
      actorId: readString([
        'actorId',
        'senderId',
        'userId',
        'requesterId',
        'fromUserId',
      ]),
      actorName: readString(
        ['actorName', 'senderName', 'authorName', 'name', 'userName', 'username'],
        payloadData,
      ),
      actorPhotoUrl:
          readString(['actorPhotoUrl', 'photoURL', 'photoUrl', 'userPhotoUrl']),
      message: message,
      postImageUrl: readString(['postImageUrl', 'imageUrl']),
      jobId: readString(['jobId', 'job_id'], payloadData),
      requestId: readString(
          ['connectionId', 'requestId', 'connectionRequestId', 'id']),
      requestStatus: ConnectionStatus.values.firstWhere(
        (item) =>
            item.toString().split('.').last ==
            (readString(['requestStatus', 'status']).isEmpty
                    ? 'none'
                    : readString(['requestStatus', 'status']))
                .toLowerCase(),
        orElse: () => ConnectionStatus.none,
      ),
      isRead: json['isRead'] == true,
      createdAt: createdAtValue is String
          ? DateTime.tryParse(createdAtValue) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  factory AppNotificationModel.fromRequest(ConnectionRequestModel request) {
    return AppNotificationModel(
      id: request.id,
      type: 'connection_request',
      actorId: request.senderId,
      actorName: request.senderName,
      actorPhotoUrl: request.senderPhotoUrl,
      message: request.message.isEmpty
          ? 'sent you a connection request'
          : request.message,
      postImageUrl: '',
      jobId: '',
      requestId: request.id,
      requestStatus: request.status,
      isRead: false,
      createdAt: request.createdAt,
    );
  }
}
