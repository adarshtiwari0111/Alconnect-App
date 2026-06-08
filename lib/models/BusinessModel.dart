/// Domain model for a business profile and its metadata.
library;
import 'package:alconnect/features/business/presentation/constants/business_form_constants.dart';

class BusinessModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String ownerId;
  final String ownerName;
  final String logoUrl;
  final String coverImageUrl;
  final String location;
  final String website;
  final String contactEmail;
  final String contactPhone;
  final List<String> collaborators;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isVerified;
  final int viewCount;
  final int collaborationCount;

  // Create-business / feed card fields
  final String founderName;
  final String domain;
  final String numberOfEmployees;
  final String tagline;
  final String vision;
  final String stage;
  final String establishmentYear;
  final String aboutCompany;
  final String lookingForRole;
  final List<String> lookingFor;
  final String teamSize;
  final String founderPhotoUrl;
  final String founderRole;
  final bool isVerifiedAlumni;

  BusinessModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.ownerId,
    required this.ownerName,
    required this.logoUrl,
    required this.coverImageUrl,
    required this.location,
    required this.website,
    required this.contactEmail,
    required this.contactPhone,
    required this.collaborators,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    required this.isVerified,
    required this.viewCount,
    required this.collaborationCount,
    this.founderName = '',
    this.domain = '',
    this.numberOfEmployees = '',
    this.tagline = '',
    this.vision = '',
    this.stage = '',
    this.establishmentYear = '',
    this.aboutCompany = '',
    this.lookingForRole = '',
    this.lookingFor = const [],
    this.teamSize = '',
    this.founderPhotoUrl = '',
    this.founderRole = 'Founder',
    this.isVerifiedAlumni = false,
  });

  String get displayDescription =>
      aboutCompany.isNotEmpty ? aboutCompany : description;

  String get displayTeamSize {
    if (teamSize.isNotEmpty) return teamSize;
    if (numberOfEmployees.isEmpty) return '';
    return numberOfEmployees.contains('team')
        ? numberOfEmployees
        : '$numberOfEmployees team';
  }

  String get displayFounderName =>
      founderName.isNotEmpty ? founderName : ownerName;

  /// Industry label shown on cards and profile header.
  String get displayIndustry => category.trim();

  /// Subtitle combining industry and specific domain.
  String get displayIndustrySubtitle {
    if (domain.isNotEmpty && category.isNotEmpty && domain != category) {
      return '$category • $domain';
    }
    return category.isNotEmpty ? category : domain;
  }

  /// Build API payload for PUT /businesses/:id
  Map<String, dynamic> toUpdatePayload() {
    final payload = toCreatePayload();
    payload['industry'] = category.trim();
    final meta = Map<String, dynamic>.from(
      payload['metadata'] as Map<String, dynamic>,
    );
    meta['industry'] = category.trim();
    meta['domain'] = domain.trim();
    if (contactEmail.trim().isNotEmpty) {
      meta['contactEmail'] = contactEmail.trim();
    }
    payload['metadata'] = meta;
    return payload;
  }

  static String _str(dynamic value) => value?.toString() ?? '';

  static List<String> _strList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
    }
    return const [];
  }

  static Map<String, dynamic> _metadata(Map<String, dynamic> json) {
    final raw = json['metadata'];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return const {};
  }

  static Map<String, dynamic>? _ownerMap(Map<String, dynamic> json) {
    final owner = json['owner'];
    if (owner is Map<String, dynamic>) return owner;
    if (owner is Map) return Map<String, dynamic>.from(owner);
    return null;
  }

  static List<String> _lookingForFromRole(String role) {
    final normalized = role.trim().toLowerCase();
    if (normalized.contains('fund')) {
      return const ['Raise Fund'];
    }
    if (normalized.contains('partner')) {
      return const ['Partnership'];
    }
    if (normalized.contains('intern') || normalized.contains('job')) {
      return const ['Intern'];
    }
    if (normalized.contains('collab')) {
      return const ['Collaboration'];
    }
    if (normalized.contains('invest')) {
      return const ['Raise Fund'];
    }
    if (role.isNotEmpty) {
      return BusinessFormConstants.normalizeLookingForList([role]);
    }
    return const [];
  }

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    final meta = _metadata(json);
    final owner = _ownerMap(json);

    final ownerName = _str(json['ownerName']).isNotEmpty
        ? _str(json['ownerName'])
        : _str(owner?['name']);

    final founderPhotoUrl = _str(json['founderPhotoUrl']).isNotEmpty
        ? _str(json['founderPhotoUrl'])
        : _str(owner?['photoURL'] ?? owner?['photoUrl']);

    final founderName = _str(json['founderName']).isNotEmpty
        ? _str(json['founderName'])
        : _str(meta['founderName']).isNotEmpty
            ? _str(meta['founderName'])
            : ownerName;

    final numberOfEmployees = _str(json['numberOfEmployees']).isNotEmpty
        ? _str(json['numberOfEmployees'])
        : _str(meta['numberOfEmployees']);

    final teamSize = _str(json['teamSize']).isNotEmpty
        ? _str(json['teamSize'])
        : _str(meta['teamSize']);

    final lookingForRole = _str(json['lookingForRole']).isNotEmpty
        ? _str(json['lookingForRole'])
        : _str(meta['lookingForRole']);

    var lookingFor = _strList(json['lookingFor']);
    if (lookingFor.isEmpty) lookingFor = _strList(meta['lookingFor']);
    if (lookingFor.isEmpty && lookingForRole.isNotEmpty) {
      lookingFor = _lookingForFromRole(lookingForRole);
    }
    lookingFor = BusinessFormConstants.normalizeLookingForList(lookingFor);

    final aboutCompany = _str(json['aboutCompany']).isNotEmpty
        ? _str(json['aboutCompany'])
        : _str(meta['aboutCompany']);

    final description = _str(json['description']).isNotEmpty
        ? _str(json['description'])
        : aboutCompany;

    final category = _str(json['category']).isNotEmpty
        ? _str(json['category'])
        : _str(json['industry']).isNotEmpty
            ? _str(json['industry'])
            : _str(meta['industry']).isNotEmpty
                ? _str(meta['industry'])
                : _str(meta['category']);

    return BusinessModel(
      id: _str(json['id']),
      name: _str(json['name']).isNotEmpty
          ? _str(json['name'])
          : _str(json['companyName']),
      description: description,
      category: category,
      ownerId: _str(json['ownerId']).isNotEmpty
          ? _str(json['ownerId'])
          : _str(owner?['id']),
      ownerName: ownerName,
      logoUrl: _str(json['logoUrl']),
      coverImageUrl: _str(json['coverImageUrl']),
      location: _str(json['location']).isNotEmpty
          ? _str(json['location'])
          : _str(meta['location']),
      website: _str(json['website']).isNotEmpty
          ? _str(json['website'])
          : _str(json['websiteLink']).isNotEmpty
              ? _str(json['websiteLink'])
              : _str(meta['websiteLink']),
      contactEmail: _str(json['contactEmail']).isNotEmpty
          ? _str(json['contactEmail'])
          : _str(meta['contactEmail']),
      contactPhone: _str(json['contactPhone']),
      collaborators: _strList(json['collaborators']),
      tags: _strList(json['tags']),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      isVerified: json['isVerified'] == true,
      viewCount: json['viewCount'] is int
          ? json['viewCount'] as int
          : int.tryParse(_str(json['viewCount'])) ?? 0,
      collaborationCount: json['collaborationCount'] is int
          ? json['collaborationCount'] as int
          : int.tryParse(_str(json['collaborationCount'])) ?? 0,
      founderName: founderName,
      domain: _str(json['domain']).isNotEmpty
          ? _str(json['domain'])
          : _str(meta['domain']),
      numberOfEmployees: numberOfEmployees,
      tagline: _str(json['tagline']).isNotEmpty
          ? _str(json['tagline'])
          : _str(meta['tagline']),
      vision: _str(json['vision']).isNotEmpty
          ? _str(json['vision'])
          : _str(meta['vision']),
      stage: _str(json['stage']).isNotEmpty
          ? _str(json['stage'])
          : _str(meta['stage']),
      establishmentYear: _str(json['establishmentYear']).isNotEmpty
          ? _str(json['establishmentYear'])
          : _str(meta['establishmentYear']),
      aboutCompany: aboutCompany,
      lookingForRole: lookingForRole,
      lookingFor: lookingFor,
      teamSize: teamSize,
      founderPhotoUrl: founderPhotoUrl,
      founderRole: _str(json['founderRole']).isNotEmpty
          ? _str(json['founderRole'])
          : _str(meta['founderRole']).isNotEmpty
              ? _str(meta['founderRole'])
              : 'Founder',
      isVerifiedAlumni: json['isVerifiedAlumni'] == true ||
          json['isAlumni'] == true ||
          owner?['isVerified'] == true,
    );
  }

  BusinessModel copyWith({int? viewCount, int? collaborationCount}) {
    return BusinessModel(
      id: id,
      name: name,
      description: description,
      category: category,
      ownerId: ownerId,
      ownerName: ownerName,
      logoUrl: logoUrl,
      coverImageUrl: coverImageUrl,
      location: location,
      website: website,
      contactEmail: contactEmail,
      contactPhone: contactPhone,
      collaborators: collaborators,
      tags: tags,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isVerified: isVerified,
      viewCount: viewCount ?? this.viewCount,
      collaborationCount: collaborationCount ?? this.collaborationCount,
      founderName: founderName,
      domain: domain,
      numberOfEmployees: numberOfEmployees,
      tagline: tagline,
      vision: vision,
      stage: stage,
      establishmentYear: establishmentYear,
      aboutCompany: aboutCompany,
      lookingForRole: lookingForRole,
      lookingFor: lookingFor,
      teamSize: teamSize,
      founderPhotoUrl: founderPhotoUrl,
      founderRole: founderRole,
      isVerifiedAlumni: isVerifiedAlumni,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'logoUrl': logoUrl,
      'coverImageUrl': coverImageUrl,
      'location': location,
      'website': website,
      'contactEmail': contactEmail,
      'contactPhone': contactPhone,
      'collaborators': collaborators,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isVerified': isVerified,
      'viewCount': viewCount,
      'collaborationCount': collaborationCount,
      'founderName': founderName,
      'domain': domain,
      'numberOfEmployees': numberOfEmployees,
      'tagline': tagline,
      'vision': vision,
      'stage': stage,
      'establishmentYear': establishmentYear,
      'aboutCompany': aboutCompany,
      'lookingForRole': lookingForRole,
      'lookingFor': lookingFor,
      'teamSize': teamSize,
      'founderPhotoUrl': founderPhotoUrl,
      'founderRole': founderRole,
      'isVerifiedAlumni': isVerifiedAlumni,
    };
  }

  /// Payload for POST /businesses — maps UI fields to API shape.
  Map<String, dynamic> toCreatePayload() {
    final normalizedWebsite = website.trim().isEmpty
        ? null
        : website.trim().startsWith('http')
            ? website.trim()
            : 'https://${website.trim()}';

    return {
      'name': name.trim(),
      'description': (aboutCompany.isNotEmpty ? aboutCompany : description).trim(),
      'category': category.trim().isNotEmpty
          ? category.trim()
          : (domain.trim().isNotEmpty ? _domainCategory(domain) : 'Other'),
      'location': location.trim(),
      if (normalizedWebsite != null) 'website': normalizedWebsite,
      if (logoUrl.isNotEmpty) 'logoUrl': logoUrl,
      if (coverImageUrl.isNotEmpty) 'coverImageUrl': coverImageUrl,
      'metadata': {
        'founderName': founderName.trim(),
        'domain': domain.trim(),
        'industry': category.trim(),
        'numberOfEmployees': numberOfEmployees.trim(),
        'tagline': tagline.trim(),
        'vision': vision.trim(),
        'stage': stage.trim(),
        if (establishmentYear.trim().isNotEmpty)
          'establishmentYear': int.tryParse(establishmentYear.trim()) ??
              establishmentYear.trim(),
        'aboutCompany': aboutCompany.trim(),
        'lookingForRole': lookingForRole.trim(),
        'lookingFor': lookingFor,
        'teamSize': displayTeamSize,
      },
    };
  }

  static String _domainCategory(String domain) {
    final parts = domain.split('.');
    if (parts.isEmpty) return 'Other';
    final label = parts.first.replaceAll('-', ' ');
    if (label.isEmpty) return 'Other';
    return label[0].toUpperCase() + label.substring(1);
  }
}

class CollaborationRequestModel {
  final String id;
  final String businessId;
  final String userId;
  final String userName;
  final String userPhotoUrl;
  final String message;
  final String status; // pending, accepted, rejected
  final DateTime createdAt;
  final DateTime updatedAt;

  CollaborationRequestModel({
    required this.id,
    required this.businessId,
    required this.userId,
    required this.userName,
    required this.userPhotoUrl,
    required this.message,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CollaborationRequestModel.fromJson(Map<String, dynamic> json) {
    return CollaborationRequestModel(
      id: json['id']?.toString() ?? '',
      businessId: json['businessId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      userName: json['userName']?.toString() ?? '',
      userPhotoUrl: json['userPhotoUrl']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessId': businessId,
      'userId': userId,
      'userName': userName,
      'userPhotoUrl': userPhotoUrl,
      'message': message,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

class BusinessInterestModel {
  final String id;
  final String businessId;
  final String userId;
  final String interestType;
  final String message;
  final DateTime createdAt;
  final String userName;
  final String userPhotoUrl;
  final String userHeadline;

  BusinessInterestModel({
    required this.id,
    required this.businessId,
    required this.userId,
    required this.interestType,
    required this.message,
    required this.createdAt,
    this.userName = '',
    this.userPhotoUrl = '',
    this.userHeadline = '',
  });

  factory BusinessInterestModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    Map<String, dynamic>? userMap;
    if (user is Map) {
      userMap = Map<String, dynamic>.from(user);
    }

    return BusinessInterestModel(
      id: json['id']?.toString() ?? '',
      businessId: json['businessId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      interestType: json['interestType']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      userName: userMap?['name']?.toString() ?? '',
      userPhotoUrl: userMap?['photoURL']?.toString() ?? '',
      userHeadline: userMap?['headline']?.toString() ?? '',
    );
  }
}
