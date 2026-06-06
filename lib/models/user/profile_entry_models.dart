class ProfileExperience {
  const ProfileExperience({
    this.title = '',
    this.company = '',
    this.employmentType = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.isCurrent = false,
  });

  final String title;
  final String company;
  final String employmentType;
  final String location;
  final String startDate;
  final String endDate;
  final bool isCurrent;

  ProfileExperience copyWith({
    String? title,
    String? company,
    String? employmentType,
    String? location,
    String? startDate,
    String? endDate,
    bool? isCurrent,
  }) {
    return ProfileExperience(
      title: title ?? this.title,
      company: company ?? this.company,
      employmentType: employmentType ?? this.employmentType,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isCurrent: isCurrent ?? this.isCurrent,
    );
  }

  factory ProfileExperience.fromJson(Map<String, dynamic> json) {
    return ProfileExperience(
      title: _readString(json, ['title', 'designation', 'role']),
      company: _readString(json, ['company', 'organization']),
      employmentType: _readString(json, ['employmentType', 'type']),
      location: _readString(json, ['location', 'city']),
      startDate: _readString(json, ['startDate', 'start']),
      endDate: _readString(json, ['endDate', 'end']),
      isCurrent: json['isCurrent'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title.trim(),
      'company': company.trim(),
      'employmentType': employmentType.trim(),
      'location': location.trim(),
      'startDate': startDate.trim(),
      'endDate': endDate.trim(),
      'isCurrent': isCurrent,
    };
  }

  bool get hasContent =>
      title.trim().isNotEmpty ||
      company.trim().isNotEmpty ||
      employmentType.trim().isNotEmpty ||
      location.trim().isNotEmpty ||
      startDate.trim().isNotEmpty ||
      endDate.trim().isNotEmpty;

  static List<ProfileExperience> listFromJson(dynamic json) {
    if (json is! List) return const [];
    return json
        .whereType<Map>()
        .map(
          (item) => ProfileExperience.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where((item) => item.hasContent)
        .toList(growable: false);
  }

  static List<Map<String, dynamic>> listToJson(List<ProfileExperience> items) {
    return items
        .where((item) => item.hasContent)
        .map((item) => item.toJson())
        .toList(growable: false);
  }
}

class ProfileEducation {
  const ProfileEducation({
    this.school = '',
    this.degree = '',
    this.fieldOfStudy = '',
    this.startYear = '',
    this.endYear = '',
  });

  final String school;
  final String degree;
  final String fieldOfStudy;
  final String startYear;
  final String endYear;

  ProfileEducation copyWith({
    String? school,
    String? degree,
    String? fieldOfStudy,
    String? startYear,
    String? endYear,
  }) {
    return ProfileEducation(
      school: school ?? this.school,
      degree: degree ?? this.degree,
      fieldOfStudy: fieldOfStudy ?? this.fieldOfStudy,
      startYear: startYear ?? this.startYear,
      endYear: endYear ?? this.endYear,
    );
  }

  factory ProfileEducation.fromJson(Map<String, dynamic> json) {
    return ProfileEducation(
      school: _readString(json, ['school', 'institution', 'college']),
      degree: _readString(json, ['degree']),
      fieldOfStudy: _readString(json, ['fieldOfStudy', 'department', 'branch']),
      startYear: _readString(json, ['startYear', 'start']),
      endYear: _readString(json, ['endYear', 'batch', 'end']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'school': school.trim(),
      'degree': degree.trim(),
      'fieldOfStudy': fieldOfStudy.trim(),
      'startYear': startYear.trim(),
      'endYear': endYear.trim(),
    };
  }

  bool get hasContent =>
      school.trim().isNotEmpty ||
      degree.trim().isNotEmpty ||
      fieldOfStudy.trim().isNotEmpty ||
      startYear.trim().isNotEmpty ||
      endYear.trim().isNotEmpty;

  static List<ProfileEducation> listFromJson(dynamic json) {
    if (json is! List) return const [];
    return json
        .whereType<Map>()
        .map(
          (item) => ProfileEducation.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .where((item) => item.hasContent)
        .toList(growable: false);
  }

  static List<Map<String, dynamic>> listToJson(List<ProfileEducation> items) {
    return items
        .where((item) => item.hasContent)
        .map((item) => item.toJson())
        .toList(growable: false);
  }

  /// Splits legacy batch strings like `2019-2022` into separate year fields.
  ProfileEducation withNormalizedYears() {
    final parsed = parseProfileEducationYears(this);
    return copyWith(
      startYear: parsed.start?.toString() ?? '',
      endYear: parsed.end?.toString() ?? '',
    );
  }
}

/// Parsed start/end years for education forms.
class ProfileEducationYears {
  const ProfileEducationYears({this.start, this.end});

  final int? start;
  final int? end;
}

/// Returns a single 4-digit year when [raw] is exactly that, otherwise null.
int? parseEducationYearValue(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  if (RegExp(r'^\d{4}$').hasMatch(trimmed)) {
    return int.tryParse(trimmed);
  }
  return null;
}

/// Resolves dropdown values from separate fields or legacy batch ranges.
ProfileEducationYears parseProfileEducationYears(ProfileEducation education) {
  final directStart = parseEducationYearValue(education.startYear);
  final directEnd = parseEducationYearValue(education.endYear);

  if (directStart != null && directEnd != null) {
    return ProfileEducationYears(start: directStart, end: directEnd);
  }

  for (final field in [education.endYear, education.startYear]) {
    final range = _parseYearRangeString(field);
    if (range.start != null || range.end != null) {
      return ProfileEducationYears(
        start: directStart ?? range.start,
        end: directEnd ?? range.end,
      );
    }
  }

  return ProfileEducationYears(start: directStart, end: directEnd);
}

ProfileEducationYears _parseYearRangeString(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return const ProfileEducationYears();

  final match = RegExp(r'(\d{4})\s*[-–—/]\s*(\d{4})').firstMatch(trimmed);
  if (match != null) {
    return ProfileEducationYears(
      start: int.parse(match.group(1)!),
      end: int.parse(match.group(2)!),
    );
  }

  final single = parseEducationYearValue(trimmed);
  return ProfileEducationYears(end: single);
}

String _readString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    final normalized = value.toString().trim();
    if (normalized.isNotEmpty &&
        normalized.toLowerCase() != 'nill' &&
        normalized.toLowerCase() != 'null') {
      return normalized;
    }
  }
  return '';
}
