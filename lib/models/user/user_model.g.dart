// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserAppImpl _$$UserAppImplFromJson(Map<String, dynamic> json) =>
    _$UserAppImpl(
      email: json['email'] as String? ?? "",
      name: json['name'] as String? ?? "",
      id: json['id'] as String? ?? "",
      photoURL: json['photoURL'] as String? ?? "",
      coverImageUrl: json['coverImageUrl'] as String? ?? "",
      department: json['department'] as String? ?? "",
      batch: json['batch'] as String? ?? "",
      degree: json['degree'] as String? ?? "",
      instituteId: _readInstituteId(json, 'instituteId') == null
          ? ""
          : _instituteIdFromJson(_readInstituteId(json, 'instituteId')),
      mobile: json['mobile'] as String? ?? "",
      designation: json['designation'] as String? ?? "",
      company: json['company'] as String? ?? "",
      city: json['city'] as String? ?? "",
      state: json['state'] as String? ?? "",
      country: json['country'] as String? ?? "",
      headline: json['headline'] as String? ?? "",
      skills: json['skills'] == null ? "" : _skillsFromJson(json['skills']),
      linkedin: json['linkedin'] as String? ?? "",
      experiences: json['experiences'] == null
          ? const <ProfileExperience>[]
          : ProfileExperience.listFromJson(json['experiences']),
      educations: json['educations'] == null
          ? const <ProfileEducation>[]
          : ProfileEducation.listFromJson(json['educations']),
      role: json['role'] == null ? "" : _roleFromJson(json['role']),
      profileCompleted: json['profileCompleted'] as bool? ?? false,
      emailVerified: json['emailVerified'] == null
          ? false
          : _coerceUserVerifiedBool(json['emailVerified']),
      mobileVerified: json['mobileVerified'] == null
          ? false
          : _coerceUserVerifiedBool(json['mobileVerified']),
      mobileVerifiedAt: _mobileVerifiedAtFromJson(json['mobileVerifiedAt']),
      userVerified: json['userVerified'] == null
          ? false
          : _coerceUserVerifiedBool(json['userVerified']),
      isVerified: _readUserVerifiedValue(json, 'isVerified') == null
          ? false
          : _coerceUserVerifiedBool(_readUserVerifiedValue(json, 'isVerified')),
      verificationStatus:
          _readVerificationStatusValue(json, 'verificationStatus') == null
              ? 'unverified'
              : _verificationStatusFromJson(
                  _readVerificationStatusValue(json, 'verificationStatus')),
      canPostJobs: json['canPostJobs'] == null
          ? false
          : _coerceUserVerifiedBool(json['canPostJobs']),
    );

Map<String, dynamic> _$$UserAppImplToJson(_$UserAppImpl instance) =>
    <String, dynamic>{
      'email': instance.email,
      'name': instance.name,
      'id': instance.id,
      'photoURL': instance.photoURL,
      'coverImageUrl': instance.coverImageUrl,
      'department': instance.department,
      'batch': instance.batch,
      'degree': instance.degree,
      'instituteId': instance.instituteId,
      'mobile': instance.mobile,
      'designation': instance.designation,
      'company': instance.company,
      'city': instance.city,
      'state': instance.state,
      'country': instance.country,
      'headline': instance.headline,
      'skills': _skillsToJson(instance.skills),
      'linkedin': instance.linkedin,
      'experiences': ProfileExperience.listToJson(instance.experiences),
      'educations': ProfileEducation.listToJson(instance.educations),
      'role': instance.role,
      'profileCompleted': instance.profileCompleted,
      'emailVerified': instance.emailVerified,
      'mobileVerified': instance.mobileVerified,
      'mobileVerifiedAt': instance.mobileVerifiedAt?.toIso8601String(),
      'userVerified': instance.userVerified,
      'isVerified': instance.isVerified,
      'verificationStatus': instance.verificationStatus,
      'canPostJobs': instance.canPostJobs,
    };
