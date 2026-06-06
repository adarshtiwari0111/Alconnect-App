enum ConnectionStatus { none, pending, accepted }

class ConnectionUserModel {
  final String id;
  final String name;
  final String photoUrl;
  final String coverImageUrl;
  final String headline;
  final String designation;
  final String company;
  final int mutualConnections;
  final ConnectionStatus connectionStatus;
  final String city;
  final String state;
  final String country;
  final String department;
  final String batch;
  final String skills;
  final bool isVerified;

  const ConnectionUserModel({
    required this.id,
    required this.name,
    required this.photoUrl,
    required this.coverImageUrl,
    required this.headline,
    this.designation = '',
    required this.company,
    required this.mutualConnections,
    required this.connectionStatus,
    this.city = '',
    this.state = '',
    this.country = '',
    this.department = '',
    this.batch = '',
    this.skills = '',
    this.isVerified = false,
  });

  String get locationDisplay {
    final parts = [city, state].where((s) => s.isNotEmpty).toList();
    return parts.join(', ');
  }

  /// Parses a connection API row (`{ status, user, connectedUser, ... }`).
  static ConnectionUserModel fromConnectionRecord(Map<String, dynamic> record) {
    final nested = record['connectedUser'] ?? record['user'];
    if (nested is Map) {
      final userMap = Map<String, dynamic>.from(
        nested is Map<String, dynamic> ? nested : Map.castFrom(nested),
      );
      final parentStatus =
          record['status'] ?? record['connectionStatus'] ?? record['requestStatus'];
      if (parentStatus != null) {
        final existing = (userMap['connectionStatus'] ?? userMap['status'])
            ?.toString()
            .trim();
        if (existing == null || existing.isEmpty) {
          userMap['connectionStatus'] = parentStatus.toString();
        }
      }
      return ConnectionUserModel.fromJson(userMap);
    }
    return ConnectionUserModel.fromJson(record);
  }

  static ConnectionStatus _parseConnectionStatus(String raw) {
    final status = raw.trim().toLowerCase();
    if (status.contains('accept') || status == 'connected') {
      return ConnectionStatus.accepted;
    }
    if (status.contains('pending') || status.contains('sent')) {
      return ConnectionStatus.pending;
    }
    return ConnectionStatus.none;
  }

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

    bool readBool(List<String> keys) {
      for (final key in keys) {
        final value = json[key] ?? user[key];
        if (value is bool) return value;
        if (value is num) return value != 0;
        if (value is String) {
          final lower = value.trim().toLowerCase();
          if (lower == 'true' || lower == '1' || lower == 'yes') {
            return true;
          }
          if (lower == 'false' || lower == '0' || lower == 'no') {
            return false;
          }
        }
      }
      return false;
    }

    final designation = readString(['designation']);
    final headline = readString(['headline', 'bio']);

    return ConnectionUserModel(
      id: readString(['id', '_id', 'userId']),
      name: readString(['name', 'userName', 'username']),
      photoUrl: readString(['photoURL', 'photoUrl', 'userPhotoUrl', 'avatar']),
      coverImageUrl: readString(['coverImageUrl', 'backgroundImage', 'banner']),
      headline: headline.isNotEmpty ? headline : designation,
      designation: designation,
      company: readString(['company', 'organization']),
      mutualConnections: readInt(['mutualConnections', 'mutualCount']),
      connectionStatus: _parseConnectionStatus(
        readString(['connectionStatus', 'status', 'requestStatus']),
      ),
      city: readString(['city']),
      state: readString(['state']),
      country: readString(['country']),
      department: readString(['department', 'major', 'degree']),
      batch: readString(['batch']),
      skills: readString(['skills']),
      isVerified: readBool([
        'isVerified',
        'verified',
        'is_verified',
        'emailVerified',
        'email_verified',
      ]),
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
  final Map<String, dynamic> senderProfile;
  final Map<String, dynamic> receiverProfile;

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
    this.senderProfile = const {},
    this.receiverProfile = const {},
  });

  factory ConnectionRequestModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> mapOf(String key) => json[key] is Map<String, dynamic>
        ? json[key] as Map<String, dynamic>
        : <String, dynamic>{};

    Map<String, dynamic> firstMap(List<String> keys) {
      for (final key in keys) {
        final value = mapOf(key);
        if (value.isNotEmpty) return value;
      }
      return <String, dynamic>{};
    }

    String readString(List<String> keys, [Map<String, dynamic>? source]) {
      for (final key in keys) {
        for (final map in [json, source ?? <String, dynamic>{}]) {
          final value = map[key];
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

    String readPartyId(
      Map<String, dynamic> party,
      List<String> partyKeys,
      List<String> rootKeys,
    ) {
      final fromParty = readString(partyKeys, party);
      if (fromParty.isNotEmpty) return fromParty;
      return readString(rootKeys);
    }

    final directionRaw = readString(['direction']);
    final direction =
        directionRaw.isEmpty ? 'received' : directionRaw.toLowerCase();
    final isSent =
        direction.contains('sent') || direction.contains('outgoing');

    var sender = firstMap(const [
      'sender',
      'from',
      'requester',
      'fromUser',
    ]);
    var receiver = firstMap(const [
      'receiver',
      'to',
      'toUser',
      'connectedUser',
    ]);
    final user = mapOf('user');

    if (user.isNotEmpty) {
      if (isSent) {
        if (receiver.isEmpty) receiver = user;
      } else {
        if (sender.isEmpty) sender = user;
      }
    }

    var senderId = readPartyId(
      sender,
      ['id', '_id', 'userId', 'senderId', 'requesterId'],
      ['senderId', 'requesterId', 'fromUserId'],
    );
    var receiverId = readPartyId(
      receiver,
      ['id', '_id', 'userId', 'receiverId', 'toUserId'],
      ['receiverId', 'toUserId'],
    );

    final rootUserId = readString(['userId']);
    if (senderId.isEmpty && rootUserId.isNotEmpty && !isSent) {
      senderId = rootUserId;
    }
    if (receiverId.isEmpty && rootUserId.isNotEmpty && isSent) {
      receiverId = rootUserId;
    }

    final createdAtValue = json['createdAt'] ?? json['updatedAt'];

    return ConnectionRequestModel(
      id: readString(['id', '_id', 'requestId']),
      senderId: senderId,
      receiverId: receiverId,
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
        (e) =>
            e.toString().split('.').last ==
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
      senderProfile: Map<String, dynamic>.from(sender),
      receiverProfile: Map<String, dynamic>.from(receiver),
    );
  }
}

class AppNotificationModel {
  final String id;
  final String type;
  final String chatId;
  final String actorId;
  final String actorName;
  final String actorPhotoUrl;
  final String message;
  final String postImageUrl;
  final String jobId;
  final String businessId;
  final String requestId;
  final ConnectionStatus requestStatus;
  final bool isRead;
  final DateTime createdAt;

  const AppNotificationModel({
    required this.id,
    required this.type,
    this.chatId = '',
    this.actorId = '',
    required this.actorName,
    required this.actorPhotoUrl,
    required this.message,
    required this.postImageUrl,
    this.jobId = '',
    this.businessId = '',
    required this.requestId,
    required this.requestStatus,
    this.isRead = false,
    required this.createdAt,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    // Notifications DB shape: { id, userId, type, payload: { connectionId, requesterId, title, body }, isRead, createdAt }
    Map<String, dynamic> _mapOf(String key) => json[key] is Map<String, dynamic>
        ? json[key] as Map<String, dynamic>
        : <String, dynamic>{};

    final payload = _mapOf('payload');
    final payloadData = payload['data'] is Map<String, dynamic>
      ? payload['data'] as Map<String, dynamic>
      : <String, dynamic>{};
    // Actor info may come under various keys depending on the backend
    final actor = _mapOf('actor').isNotEmpty
        ? _mapOf('actor')
        : _mapOf('sender').isNotEmpty
            ? _mapOf('sender')
            : _mapOf('from').isNotEmpty
                ? _mapOf('from')
                : _mapOf('requester').isNotEmpty
                    ? _mapOf('requester')
                    : _mapOf('fromUser').isNotEmpty
                        ? _mapOf('fromUser')
                        : _mapOf('user');

    String readString(List<String> keys, [Map<String, dynamic>? extra]) {
      for (final key in keys) {
        for (final source in [
          json,
          payload,
          payloadData,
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
    // message: check body/message first, title as fallback
    final message = readString(['body', 'message', 'content', 'text', 'title']);

    return AppNotificationModel(
      id: readString(['id', '_id', 'notificationId']),
      type: type.isEmpty ? 'general' : type,
      chatId: readString(['chatId', 'chatID']),
      actorId: readString([
        'actorId',
        'senderId',
        'userId',
        'requesterId',
        'fromUserId',
      ]),
      actorName: readString([
        'actorName',
        'senderName',
        'authorName',
        'requesterName',
        'name',
        'userName',
        'username'
      ]),
      actorPhotoUrl:
          readString(['actorPhotoUrl', 'photoURL', 'photoUrl', 'userPhotoUrl']),
      message: message,
      postImageUrl: readString(['postImageUrl', 'imageUrl']),
      jobId: readString(['jobId', 'job_id']),
      businessId: readString(['businessId', 'business_id']),
      // connectionId lives inside payload
      requestId: readString(
          ['connectionId', 'requestId', 'connectionRequestId', 'connection_id']),
      requestStatus: ConnectionStatus.values.firstWhere(
        (e) =>
            e.toString().split('.').last ==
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
      chatId: '',
      actorId: request.senderId,
      actorName: request.senderName,
      actorPhotoUrl: request.senderPhotoUrl,
      message: request.message.isEmpty
          ? 'sent you a connection request'
          : request.message,
      postImageUrl: '',
      jobId: '',
      businessId: '',
      requestId: request.id,
      requestStatus: request.status,
      isRead: false,
      createdAt: request.createdAt,
    );
  }
}
