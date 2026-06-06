/// Job listing model used by jobs feed and details pages.
class Job {
  final String id;
  final String title;
  final String company;
  final String location;
  final String companyLogoUrl;
  final String? description;
  final DateTime createdAt;
  final double? salaryMin;
  final double? salaryMax;
  final String currency;
  final int applicantsCount;
  final bool isOpen;
  final String jobType;
  final String workType;
  final String? documentUrl;
  final String? documentFileName;
  final String? documentMimeType;
  final String postedBy;
  final String? posterName;
  final String? posterPhotoUrl;
  final String? compensation;
  final DateTime? applicationDeadline;
  final String? eligibility;
  final String? companyAbout;
  final String? skillsRequired;
  final String? applyLink;

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.companyLogoUrl,
    this.description,
    required this.createdAt,
    this.salaryMin,
    this.salaryMax,
    this.currency = '₹',
    this.applicantsCount = 0,
    this.isOpen = true,
    this.jobType = '',
    this.workType = '',
    this.documentUrl,
    this.documentFileName,
    this.documentMimeType,
    this.postedBy = '',
    this.posterName,
    this.posterPhotoUrl,
    this.compensation,
    this.applicationDeadline,
    this.eligibility,
    this.companyAbout,
    this.skillsRequired,
    this.applyLink,
  });

  bool isOwnedBy(String userId) =>
      userId.isNotEmpty && postedBy.isNotEmpty && postedBy == userId;

  bool get hasDocument =>
      documentUrl != null && documentUrl!.trim().isNotEmpty;

  bool get hasApplyLink =>
      applyLink != null && applyLink!.trim().isNotEmpty;

  String get displayCompensation {
    final text = compensation?.trim();
    if (text != null && text.isNotEmpty) {
      return _formatCompensationText(text);
    }
    return salaryRange;
  }

  String _formatCompensationText(String text) {
    final digitsOnly = text.replaceAll(RegExp(r'[^\d.]'), '');
    if (digitsOnly.isEmpty || digitsOnly != text.replaceAll(RegExp(r'\s'), '')) {
      return text;
    }
    final value = double.tryParse(digitsOnly);
    if (value == null) return text;
    if (value >= 100000) {
      final lpa = value / 100000;
      final formatted = lpa == lpa.roundToDouble()
          ? lpa.toInt().toString()
          : lpa.toStringAsFixed(1);
      return '$formatted LPA';
    }
    if (value >= 1000) {
      final k = value / 1000;
      final formatted =
          k == k.roundToDouble() ? k.toInt().toString() : k.toStringAsFixed(1);
      return '${currency}$formatted K';
    }
    return '$currency${value.toInt()}';
  }

  bool get showsLocation {
    final loc = location.trim().toLowerCase().replaceAll(' ', '');
    return loc.isNotEmpty && loc != 'remote' && loc != 'onsite' && loc != 'on-site';
  }

  bool get isNew =>
      DateTime.now().difference(createdAt) < const Duration(hours: 48);

  String get locationDisplayLine {
    if (showsLocation && workType.isNotEmpty) {
      return '${location.trim()} (${workType.trim()})';
    }
    if (showsLocation) return location.trim();
    if (workType.isNotEmpty) return workType.trim();
    return location.trim();
  }

  String get jobTypeLabel {
    final type = jobType.trim();
    return type.isNotEmpty ? type : 'Full-time';
  }

  bool get hasCompensationMeta => displayCompensation.isNotEmpty;

  /// Plain text fallback (e.g. accessibility); UI prefers [jobTypeLabel] + dot + pay.
  String get jobTypeAndCompensationLine {
    final pay = displayCompensation;
    if (pay.isNotEmpty) return '$jobTypeLabel · $pay';
    return jobTypeLabel;
  }

  String get posterDisplayName {
    final name = posterName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return 'Hiring team';
  }

  List<String> get skillTags {
    final raw = skillsRequired?.trim();
    if (raw == null || raw.isEmpty) return const [];
    return raw
        .split(RegExp(r'[,;|]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .take(6)
        .toList();
  }

  factory Job.fromJson(Map<String, dynamic> json) {
    num? parseNum(dynamic v) => v is num ? v : (v is String ? num.tryParse(v) : null);

    return Job(
      id: '${json['_id'] ?? json['id'] ?? ''}',
      title: json['title'] ?? '',
      company: json['company'] ?? '',
      location: json['location'] ?? '',
      companyLogoUrl: json['companyLogoUrl'] ?? '',
      description: json['description'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      salaryMin: parseNum(json['salaryMin'])?.toDouble(),
      salaryMax: parseNum(json['salaryMax'])?.toDouble(),
      currency: json['currency'] ?? '₹',
      applicantsCount: (parseNum(json['applicantsCount']) ?? parseNum(json['applicants']))?.toInt() ?? 0,
      isOpen: json['isOpen'] != false,
      jobType: json['jobType'] ?? json['type'] ?? '',
      workType: json['workType'] ?? '',
      documentUrl: json['documentUrl'] as String?,
      documentFileName: json['documentFileName'] as String?,
      documentMimeType: json['documentMimeType'] as String?,
      postedBy: '${json['postedBy'] ?? ''}',
      posterName: json['posterName'] as String?,
      posterPhotoUrl: json['posterPhotoUrl'] as String? ??
          json['posterPhotoURL'] as String?,
      compensation: json['compensation'] as String?,
      applicationDeadline: DateTime.tryParse(
        '${json['applicationDeadline'] ?? ''}',
      ),
      eligibility: json['eligibility'] as String?,
      companyAbout: json['companyAbout'] as String?,
      skillsRequired: json['skillsRequired'] as String? ??
          (json['skills'] is String ? json['skills'] as String : null),
      applyLink: json['applyLink'] as String? ?? json['applicationLink'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'company': company,
      'location': location,
      'companyLogoUrl': companyLogoUrl,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'salaryMin': salaryMin,
      'salaryMax': salaryMax,
      'currency': currency,
      'applicantsCount': applicantsCount,
      'isOpen': isOpen,
      'jobType': jobType,
      'workType': workType,
      'documentUrl': documentUrl,
      'documentFileName': documentFileName,
      'documentMimeType': documentMimeType,
      'postedBy': postedBy,
      if (compensation != null) 'compensation': compensation,
      if (applicationDeadline != null)
        'applicationDeadline': applicationDeadline!.toIso8601String(),
      if (eligibility != null) 'eligibility': eligibility,
      if (companyAbout != null) 'companyAbout': companyAbout,
      if (skillsRequired != null) 'skillsRequired': skillsRequired,
      if (applyLink != null) 'applyLink': applyLink,
    };
  }

  String get salaryRange {
    if (salaryMin == null && salaryMax == null) return '';
    final minStr = salaryMin != null ? _formatSalary(salaryMin!) : '';
    final maxStr = salaryMax != null ? _formatSalary(salaryMax!) : '';
    if (minStr.isNotEmpty && maxStr.isNotEmpty) return '$currency$minStr - $currency$maxStr';
    if (minStr.isNotEmpty) return '$currency$minStr+';
    return '$currency$maxStr';
  }

  String _formatSalary(double val) {
    if (val >= 100000) return '${(val / 100000).toStringAsFixed(val % 100000 == 0 ? 0 : 1)}L';
    if (val >= 1000) return '${(val / 1000).toStringAsFixed(val % 1000 == 0 ? 0 : 1)}K';
    return val.toStringAsFixed(0);
  }
}
