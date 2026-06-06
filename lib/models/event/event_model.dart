import 'package:alconnect/models/event/event_category_model.dart';

class EventOrganizer {
  final String userId;
  final String name;
  final String photoUrl;
  final String role;
  final bool isVerified;

  const EventOrganizer({
    required this.userId,
    required this.name,
    this.photoUrl = '',
    this.role = 'organizer',
    this.isVerified = false,
  });

  factory EventOrganizer.fromJson(Map<String, dynamic> j) {
    final user = j['user'] as Map<String, dynamic>? ?? {};
    return EventOrganizer(
      userId: user['id'] as String? ?? '',
      name: user['name'] as String? ?? '',
      photoUrl: user['photoURL'] as String? ?? '',
      role: j['role'] as String? ?? 'organizer',
      isVerified: j['isVerified'] as bool? ?? false,
    );
  }
}

class EventSpeaker {
  final String userId;
  final String name;
  final String photoUrl;
  final String headline;
  final String bio;
  final String topic;

  const EventSpeaker({
    required this.userId,
    required this.name,
    this.photoUrl = '',
    this.headline = '',
    this.bio = '',
    this.topic = '',
  });

  factory EventSpeaker.fromJson(Map<String, dynamic> j) {
    final user = j['user'] as Map<String, dynamic>? ?? {};
    return EventSpeaker(
      userId: user['id'] as String? ?? '',
      name: user['name'] as String? ?? '',
      photoUrl: user['photoURL'] as String? ?? '',
      headline: user['headline'] as String? ?? '',
      bio: j['bio'] as String? ?? '',
      topic: j['topic'] as String? ?? '',
    );
  }
}

class EventModel {
  final int id;
  final String title;
  final String shortDescription;
  final String description;
  final String? bannerUrl;
  final String eventType;
  final DateTime eventDate;
  final DateTime? eventEndDate;
  final String venue;
  final String virtualLink;
  final int prizePool;
  final int registrationLimit;
  final DateTime? registrationDeadline;
  final String contactPerson;
  final String contactEmail;
  final List<String> highlights;
  final String additionalNotes;
  final String visibility;
  final bool allowChat;
  final bool allowTeamMatching;
  final String status;
  final bool isFeatured;
  final int viewCount;
  final int registrationCount;
  final String websiteUrl;
  final String instagramUrl;
  final String creatorId;
  final String creatorName;
  final String creatorPhotoUrl;
  final List<EventCategory> categories;
  final List<EventOrganizer> organizers;
  final List<EventSpeaker> speakers;

  const EventModel({
    required this.id,
    required this.title,
    this.shortDescription = '',
    this.description = '',
    this.bannerUrl,
    this.eventType = 'offline',
    required this.eventDate,
    this.eventEndDate,
    this.venue = '',
    this.virtualLink = '',
    this.prizePool = 0,
    this.registrationLimit = 0,
    this.registrationDeadline,
    this.contactPerson = '',
    this.contactEmail = '',
    this.highlights = const [],
    this.additionalNotes = '',
    this.visibility = 'public',
    this.allowChat = true,
    this.allowTeamMatching = false,
    this.status = 'pending_review',
    this.isFeatured = false,
    this.viewCount = 0,
    this.registrationCount = 0,
    this.websiteUrl = '',
    this.instagramUrl = '',
    this.creatorId = '',
    this.creatorName = '',
    this.creatorPhotoUrl = '',
    this.categories = const [],
    this.organizers = const [],
    this.speakers = const [],
  });

  factory EventModel.fromJson(Map<String, dynamic> j) {
    DateTime parseDate(dynamic v) {
      if (v == null) return DateTime.now();
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return DateTime.now();
      }
    }

    DateTime? parseDateOpt(dynamic v) {
      if (v == null) return null;
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return null;
      }
    }

    List<String> parseStrList(dynamic v) {
      if (v is List) return v.map((e) => e.toString()).toList();
      return [];
    }

    final creator = j['creator'] as Map<String, dynamic>? ?? {};

    return EventModel(
      id: _readInt(j['id']),
      title: j['title'] as String? ?? '',
      shortDescription: j['shortDescription'] as String? ?? '',
      description: j['description'] as String? ?? '',
      bannerUrl: j['bannerUrl'] as String?,
      eventType: j['eventType'] as String? ?? 'offline',
      eventDate: parseDate(j['eventDate']),
      eventEndDate: parseDateOpt(j['eventEndDate']),
      venue: j['venue'] as String? ?? '',
      virtualLink: j['virtualLink'] as String? ?? '',
      prizePool: j['prizePool'] as int? ?? 0,
      registrationLimit: j['registrationLimit'] as int? ?? 0,
      registrationDeadline: parseDateOpt(j['registrationDeadline']),
      contactPerson: j['contactPerson'] as String? ?? '',
      contactEmail: j['contactEmail'] as String? ?? '',
      highlights: parseStrList(j['highlights']),
      additionalNotes: j['additionalNotes'] as String? ?? '',
      visibility: j['visibility'] as String? ?? 'public',
      allowChat: j['allowChat'] as bool? ?? true,
      allowTeamMatching: j['allowTeamMatching'] as bool? ?? false,
      status: j['status'] as String? ?? 'pending_review',
      isFeatured: j['isFeatured'] as bool? ?? false,
      viewCount: j['viewCount'] as int? ?? 0,
      registrationCount: j['registrationCount'] as int? ?? 0,
      websiteUrl: j['websiteUrl'] as String? ?? '',
      instagramUrl: j['instagramUrl'] as String? ?? '',
      creatorId: creator['id'] as String? ?? '',
      creatorName: creator['name'] as String? ?? '',
      creatorPhotoUrl: creator['photoURL'] as String? ?? '',
      categories: (j['categories'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(EventCategory.fromJson)
          .toList(),
      organizers: (j['organizers'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(EventOrganizer.fromJson)
          .toList(),
      speakers: (j['speakers'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(EventSpeaker.fromJson)
          .toList(),
    );
  }

  bool get isOnline => eventType == 'online';
  bool get isHybrid => eventType == 'hybrid';
  bool get isOffline => eventType == 'offline';
  bool get hasPrize => prizePool > 0;
  bool get isFree => true;
  bool get isApproved => status == 'approved';
  bool get isPending => status == 'pending_review';
  bool get canEdit =>
      status == 'pending_review' || status == 'rejected' || status == 'draft';

  bool get isRegistrationOpen {
    if (registrationDeadline == null) return true;
    return DateTime.now().isBefore(registrationDeadline!);
  }

  bool get isFull =>
      registrationLimit > 0 && registrationCount >= registrationLimit;

  String get locationDisplay =>
      isOnline ? 'Online' : venue.isNotEmpty ? venue : 'TBA';

  EventCategory? get primaryCategory =>
      categories.isNotEmpty ? categories.first : null;

  static int _readInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
