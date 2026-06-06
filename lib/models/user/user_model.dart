// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alconnect/models/user/profile_entry_models.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

Object? _readUserVerifiedValue(Map<Object?, Object?> json, String key) {
  const keys = [
    'isVerified',
    'verified',
    'is_verified',
    'emailVerified',
    'email_verified',
  ];
  for (final k in keys) {
    final v = json[k];
    if (v != null) return v;
  }
  return null;
}

DateTime? _mobileVerifiedAtFromJson(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  final parsed = DateTime.tryParse(value.toString());
  return parsed;
}

bool _coerceUserVerifiedBool(Object? value) {
  if (value == null) return false;
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final lower = value.trim().toLowerCase();
    if (lower == 'true' || lower == '1' || lower == 'yes') return true;
    if (lower == 'false' || lower == '0' || lower == 'no') return false;
  }
  return false;
}

String _skillsFromJson(dynamic value) {
  if (value is List) {
    return value
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .join(', ');
  }
  return value?.toString() ?? '';
}

dynamic _skillsToJson(String value) {
  return value
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();
}

Object? _readVerificationStatusValue(Map<Object?, Object?> json, String key) {
  const keys = ['verificationStatus', 'verification_status'];
  for (final k in keys) {
    final v = json[k];
    if (v != null) return v;
  }
  return null;
}

String _verificationStatusFromJson(Object? value) {
  if (value == null) return 'unverified';
  final text = value.toString().trim();
  return text.isEmpty ? 'unverified' : text;
}

String _roleFromJson(dynamic value) {
  if (value == null) return '';
  if (value is String) return value.trim();
  if (value is Map) {
    final name = value['name'];
    if (name != null) return name.toString().trim();
  }
  return value.toString().trim();
}

Object? _readInstituteId(Map<Object?, Object?> json, String key) {
  return json['instituteId'] ?? json['instituteid'];
}

String _instituteIdFromJson(Object? value) {
  if (value == null) return '';
  return value.toString().trim();
}

@freezed
class UserApp with _$UserApp {
  const factory UserApp({
    @Default("") String email,
    @Default("") String name,
    @Default("") String id,
    @Default("") String photoURL,
    @Default("") String coverImageUrl,
    @Default("") String department,
    @Default("") String batch,
    @Default("") String degree,
    @JsonKey(readValue: _readInstituteId, fromJson: _instituteIdFromJson)
    @Default("") String instituteId,
    @Default("") String mobile,
    @Default("") String designation,
    @Default("") String company,
    @Default("") String city,
    @Default("") String state,
    @Default("") String country,
    @Default("") String headline,
    @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
    @Default("") String skills,
    @Default("") String linkedin,
    @JsonKey(
      fromJson: ProfileExperience.listFromJson,
      toJson: ProfileExperience.listToJson,
    )
    @Default(<ProfileExperience>[]) List<ProfileExperience> experiences,
    @JsonKey(
      fromJson: ProfileEducation.listFromJson,
      toJson: ProfileEducation.listToJson,
    )
    @Default(<ProfileEducation>[]) List<ProfileEducation> educations,
    @JsonKey(fromJson: _roleFromJson)
    @Default("") String role,
    @Default(false) bool profileCompleted,
    @JsonKey(fromJson: _coerceUserVerifiedBool)
    @Default(false) bool emailVerified,
    @JsonKey(fromJson: _coerceUserVerifiedBool)
    @Default(false) bool mobileVerified,
    @JsonKey(fromJson: _mobileVerifiedAtFromJson)
    DateTime? mobileVerifiedAt,
    @JsonKey(fromJson: _coerceUserVerifiedBool)
    @Default(false) bool userVerified,
    @JsonKey(readValue: _readUserVerifiedValue, fromJson: _coerceUserVerifiedBool)
    @Default(false) bool isVerified,
    @JsonKey(
      readValue: _readVerificationStatusValue,
      fromJson: _verificationStatusFromJson,
    )
    @Default('unverified') String verificationStatus,
    @JsonKey(fromJson: _coerceUserVerifiedBool)
    @Default(false) bool canPostJobs,
  }) = _UserApp;

  factory UserApp.fromJson(Map<String, dynamic> json) =>
      _$UserAppFromJson(json);
}

extension UserAppVerification on UserApp {
  /// Allowed to post jobs/internships: explicit flag, institute verification,
  /// or both email + mobile verified.
  bool get canPostJobsEffective =>
      canPostJobs ||
      userVerified ||
      (emailVerified && mobileVerified);
}

extension UserAppProfileEntries on UserApp {
  List<String> get skillsList => skills
      .split(',')
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);

  List<ProfileExperience> get resolvedExperiences {
    if (experiences.isNotEmpty) return experiences;

    final legacy = ProfileExperience(
      title: designation,
      company: company,
    );
    return legacy.hasContent ? [legacy] : const [];
  }

  List<ProfileEducation> get resolvedEducations {
    if (educations.isNotEmpty) return educations;

    final legacy = ProfileEducation(
      degree: degree,
      fieldOfStudy: department,
      endYear: batch,
    );
    return legacy.hasContent ? [legacy] : const [];
  }
}
