// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UserApp _$UserAppFromJson(Map<String, dynamic> json) {
  return _UserApp.fromJson(json);
}

/// @nodoc
mixin _$UserApp {
  String get email => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get id => throw _privateConstructorUsedError;
  String get photoURL => throw _privateConstructorUsedError;
  String get coverImageUrl => throw _privateConstructorUsedError;
  String get department => throw _privateConstructorUsedError;
  String get batch => throw _privateConstructorUsedError;
  String get degree => throw _privateConstructorUsedError;
  @JsonKey(readValue: _readInstituteId, fromJson: _instituteIdFromJson)
  String get instituteId => throw _privateConstructorUsedError;
  String get mobile => throw _privateConstructorUsedError;
  String get designation => throw _privateConstructorUsedError;
  String get company => throw _privateConstructorUsedError;
  String get city => throw _privateConstructorUsedError;
  String get state => throw _privateConstructorUsedError;
  String get country => throw _privateConstructorUsedError;
  String get headline => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
  String get skills => throw _privateConstructorUsedError;
  String get linkedin => throw _privateConstructorUsedError;
  @JsonKey(
      fromJson: ProfileExperience.listFromJson,
      toJson: ProfileExperience.listToJson)
  List<ProfileExperience> get experiences => throw _privateConstructorUsedError;
  @JsonKey(
      fromJson: ProfileEducation.listFromJson,
      toJson: ProfileEducation.listToJson)
  List<ProfileEducation> get educations => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _roleFromJson)
  String get role => throw _privateConstructorUsedError;
  bool get profileCompleted => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  bool get emailVerified => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  bool get mobileVerified => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _mobileVerifiedAtFromJson)
  DateTime? get mobileVerifiedAt => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  bool get userVerified => throw _privateConstructorUsedError;
  @JsonKey(readValue: _readUserVerifiedValue, fromJson: _coerceUserVerifiedBool)
  bool get isVerified => throw _privateConstructorUsedError;
  @JsonKey(
      readValue: _readVerificationStatusValue,
      fromJson: _verificationStatusFromJson)
  String get verificationStatus => throw _privateConstructorUsedError;
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  bool get canPostJobs => throw _privateConstructorUsedError;

  /// Serializes this UserApp to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserApp
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserAppCopyWith<UserApp> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserAppCopyWith<$Res> {
  factory $UserAppCopyWith(UserApp value, $Res Function(UserApp) then) =
      _$UserAppCopyWithImpl<$Res, UserApp>;
  @useResult
  $Res call(
      {String email,
      String name,
      String id,
      String photoURL,
      String coverImageUrl,
      String department,
      String batch,
      String degree,
      @JsonKey(readValue: _readInstituteId, fromJson: _instituteIdFromJson)
      String instituteId,
      String mobile,
      String designation,
      String company,
      String city,
      String state,
      String country,
      String headline,
      @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson) String skills,
      String linkedin,
      @JsonKey(
          fromJson: ProfileExperience.listFromJson,
          toJson: ProfileExperience.listToJson)
      List<ProfileExperience> experiences,
      @JsonKey(
          fromJson: ProfileEducation.listFromJson,
          toJson: ProfileEducation.listToJson)
      List<ProfileEducation> educations,
      @JsonKey(fromJson: _roleFromJson) String role,
      bool profileCompleted,
      @JsonKey(fromJson: _coerceUserVerifiedBool) bool emailVerified,
      @JsonKey(fromJson: _coerceUserVerifiedBool) bool mobileVerified,
      @JsonKey(fromJson: _mobileVerifiedAtFromJson) DateTime? mobileVerifiedAt,
      @JsonKey(fromJson: _coerceUserVerifiedBool) bool userVerified,
      @JsonKey(
          readValue: _readUserVerifiedValue, fromJson: _coerceUserVerifiedBool)
      bool isVerified,
      @JsonKey(
          readValue: _readVerificationStatusValue,
          fromJson: _verificationStatusFromJson)
      String verificationStatus,
      @JsonKey(fromJson: _coerceUserVerifiedBool) bool canPostJobs});
}

/// @nodoc
class _$UserAppCopyWithImpl<$Res, $Val extends UserApp>
    implements $UserAppCopyWith<$Res> {
  _$UserAppCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserApp
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? email = null,
    Object? name = null,
    Object? id = null,
    Object? photoURL = null,
    Object? coverImageUrl = null,
    Object? department = null,
    Object? batch = null,
    Object? degree = null,
    Object? instituteId = null,
    Object? mobile = null,
    Object? designation = null,
    Object? company = null,
    Object? city = null,
    Object? state = null,
    Object? country = null,
    Object? headline = null,
    Object? skills = null,
    Object? linkedin = null,
    Object? experiences = null,
    Object? educations = null,
    Object? role = null,
    Object? profileCompleted = null,
    Object? emailVerified = null,
    Object? mobileVerified = null,
    Object? mobileVerifiedAt = freezed,
    Object? userVerified = null,
    Object? isVerified = null,
    Object? verificationStatus = null,
    Object? canPostJobs = null,
  }) {
    return _then(_value.copyWith(
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      photoURL: null == photoURL
          ? _value.photoURL
          : photoURL // ignore: cast_nullable_to_non_nullable
              as String,
      coverImageUrl: null == coverImageUrl
          ? _value.coverImageUrl
          : coverImageUrl // ignore: cast_nullable_to_non_nullable
              as String,
      department: null == department
          ? _value.department
          : department // ignore: cast_nullable_to_non_nullable
              as String,
      batch: null == batch
          ? _value.batch
          : batch // ignore: cast_nullable_to_non_nullable
              as String,
      degree: null == degree
          ? _value.degree
          : degree // ignore: cast_nullable_to_non_nullable
              as String,
      instituteId: null == instituteId
          ? _value.instituteId
          : instituteId // ignore: cast_nullable_to_non_nullable
              as String,
      mobile: null == mobile
          ? _value.mobile
          : mobile // ignore: cast_nullable_to_non_nullable
              as String,
      designation: null == designation
          ? _value.designation
          : designation // ignore: cast_nullable_to_non_nullable
              as String,
      company: null == company
          ? _value.company
          : company // ignore: cast_nullable_to_non_nullable
              as String,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      state: null == state
          ? _value.state
          : state // ignore: cast_nullable_to_non_nullable
              as String,
      country: null == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String,
      headline: null == headline
          ? _value.headline
          : headline // ignore: cast_nullable_to_non_nullable
              as String,
      skills: null == skills
          ? _value.skills
          : skills // ignore: cast_nullable_to_non_nullable
              as String,
      linkedin: null == linkedin
          ? _value.linkedin
          : linkedin // ignore: cast_nullable_to_non_nullable
              as String,
      experiences: null == experiences
          ? _value.experiences
          : experiences // ignore: cast_nullable_to_non_nullable
              as List<ProfileExperience>,
      educations: null == educations
          ? _value.educations
          : educations // ignore: cast_nullable_to_non_nullable
              as List<ProfileEducation>,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      profileCompleted: null == profileCompleted
          ? _value.profileCompleted
          : profileCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      emailVerified: null == emailVerified
          ? _value.emailVerified
          : emailVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      mobileVerified: null == mobileVerified
          ? _value.mobileVerified
          : mobileVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      mobileVerifiedAt: freezed == mobileVerifiedAt
          ? _value.mobileVerifiedAt
          : mobileVerifiedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      userVerified: null == userVerified
          ? _value.userVerified
          : userVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      isVerified: null == isVerified
          ? _value.isVerified
          : isVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      verificationStatus: null == verificationStatus
          ? _value.verificationStatus
          : verificationStatus // ignore: cast_nullable_to_non_nullable
              as String,
      canPostJobs: null == canPostJobs
          ? _value.canPostJobs
          : canPostJobs // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserAppImplCopyWith<$Res> implements $UserAppCopyWith<$Res> {
  factory _$$UserAppImplCopyWith(
          _$UserAppImpl value, $Res Function(_$UserAppImpl) then) =
      __$$UserAppImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String email,
      String name,
      String id,
      String photoURL,
      String coverImageUrl,
      String department,
      String batch,
      String degree,
      @JsonKey(readValue: _readInstituteId, fromJson: _instituteIdFromJson)
      String instituteId,
      String mobile,
      String designation,
      String company,
      String city,
      String state,
      String country,
      String headline,
      @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson) String skills,
      String linkedin,
      @JsonKey(
          fromJson: ProfileExperience.listFromJson,
          toJson: ProfileExperience.listToJson)
      List<ProfileExperience> experiences,
      @JsonKey(
          fromJson: ProfileEducation.listFromJson,
          toJson: ProfileEducation.listToJson)
      List<ProfileEducation> educations,
      @JsonKey(fromJson: _roleFromJson) String role,
      bool profileCompleted,
      @JsonKey(fromJson: _coerceUserVerifiedBool) bool emailVerified,
      @JsonKey(fromJson: _coerceUserVerifiedBool) bool mobileVerified,
      @JsonKey(fromJson: _mobileVerifiedAtFromJson) DateTime? mobileVerifiedAt,
      @JsonKey(fromJson: _coerceUserVerifiedBool) bool userVerified,
      @JsonKey(
          readValue: _readUserVerifiedValue, fromJson: _coerceUserVerifiedBool)
      bool isVerified,
      @JsonKey(
          readValue: _readVerificationStatusValue,
          fromJson: _verificationStatusFromJson)
      String verificationStatus,
      @JsonKey(fromJson: _coerceUserVerifiedBool) bool canPostJobs});
}

/// @nodoc
class __$$UserAppImplCopyWithImpl<$Res>
    extends _$UserAppCopyWithImpl<$Res, _$UserAppImpl>
    implements _$$UserAppImplCopyWith<$Res> {
  __$$UserAppImplCopyWithImpl(
      _$UserAppImpl _value, $Res Function(_$UserAppImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserApp
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? email = null,
    Object? name = null,
    Object? id = null,
    Object? photoURL = null,
    Object? coverImageUrl = null,
    Object? department = null,
    Object? batch = null,
    Object? degree = null,
    Object? instituteId = null,
    Object? mobile = null,
    Object? designation = null,
    Object? company = null,
    Object? city = null,
    Object? state = null,
    Object? country = null,
    Object? headline = null,
    Object? skills = null,
    Object? linkedin = null,
    Object? experiences = null,
    Object? educations = null,
    Object? role = null,
    Object? profileCompleted = null,
    Object? emailVerified = null,
    Object? mobileVerified = null,
    Object? mobileVerifiedAt = freezed,
    Object? userVerified = null,
    Object? isVerified = null,
    Object? verificationStatus = null,
    Object? canPostJobs = null,
  }) {
    return _then(_$UserAppImpl(
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      photoURL: null == photoURL
          ? _value.photoURL
          : photoURL // ignore: cast_nullable_to_non_nullable
              as String,
      coverImageUrl: null == coverImageUrl
          ? _value.coverImageUrl
          : coverImageUrl // ignore: cast_nullable_to_non_nullable
              as String,
      department: null == department
          ? _value.department
          : department // ignore: cast_nullable_to_non_nullable
              as String,
      batch: null == batch
          ? _value.batch
          : batch // ignore: cast_nullable_to_non_nullable
              as String,
      degree: null == degree
          ? _value.degree
          : degree // ignore: cast_nullable_to_non_nullable
              as String,
      instituteId: null == instituteId
          ? _value.instituteId
          : instituteId // ignore: cast_nullable_to_non_nullable
              as String,
      mobile: null == mobile
          ? _value.mobile
          : mobile // ignore: cast_nullable_to_non_nullable
              as String,
      designation: null == designation
          ? _value.designation
          : designation // ignore: cast_nullable_to_non_nullable
              as String,
      company: null == company
          ? _value.company
          : company // ignore: cast_nullable_to_non_nullable
              as String,
      city: null == city
          ? _value.city
          : city // ignore: cast_nullable_to_non_nullable
              as String,
      state: null == state
          ? _value.state
          : state // ignore: cast_nullable_to_non_nullable
              as String,
      country: null == country
          ? _value.country
          : country // ignore: cast_nullable_to_non_nullable
              as String,
      headline: null == headline
          ? _value.headline
          : headline // ignore: cast_nullable_to_non_nullable
              as String,
      skills: null == skills
          ? _value.skills
          : skills // ignore: cast_nullable_to_non_nullable
              as String,
      linkedin: null == linkedin
          ? _value.linkedin
          : linkedin // ignore: cast_nullable_to_non_nullable
              as String,
      experiences: null == experiences
          ? _value._experiences
          : experiences // ignore: cast_nullable_to_non_nullable
              as List<ProfileExperience>,
      educations: null == educations
          ? _value._educations
          : educations // ignore: cast_nullable_to_non_nullable
              as List<ProfileEducation>,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      profileCompleted: null == profileCompleted
          ? _value.profileCompleted
          : profileCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      emailVerified: null == emailVerified
          ? _value.emailVerified
          : emailVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      mobileVerified: null == mobileVerified
          ? _value.mobileVerified
          : mobileVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      mobileVerifiedAt: freezed == mobileVerifiedAt
          ? _value.mobileVerifiedAt
          : mobileVerifiedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      userVerified: null == userVerified
          ? _value.userVerified
          : userVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      isVerified: null == isVerified
          ? _value.isVerified
          : isVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      verificationStatus: null == verificationStatus
          ? _value.verificationStatus
          : verificationStatus // ignore: cast_nullable_to_non_nullable
              as String,
      canPostJobs: null == canPostJobs
          ? _value.canPostJobs
          : canPostJobs // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserAppImpl implements _UserApp {
  const _$UserAppImpl(
      {this.email = "",
      this.name = "",
      this.id = "",
      this.photoURL = "",
      this.coverImageUrl = "",
      this.department = "",
      this.batch = "",
      this.degree = "",
      @JsonKey(readValue: _readInstituteId, fromJson: _instituteIdFromJson)
      this.instituteId = "",
      this.mobile = "",
      this.designation = "",
      this.company = "",
      this.city = "",
      this.state = "",
      this.country = "",
      this.headline = "",
      @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
      this.skills = "",
      this.linkedin = "",
      @JsonKey(
          fromJson: ProfileExperience.listFromJson,
          toJson: ProfileExperience.listToJson)
      final List<ProfileExperience> experiences = const <ProfileExperience>[],
      @JsonKey(
          fromJson: ProfileEducation.listFromJson,
          toJson: ProfileEducation.listToJson)
      final List<ProfileEducation> educations = const <ProfileEducation>[],
      @JsonKey(fromJson: _roleFromJson) this.role = "",
      this.profileCompleted = false,
      @JsonKey(fromJson: _coerceUserVerifiedBool) this.emailVerified = false,
      @JsonKey(fromJson: _coerceUserVerifiedBool) this.mobileVerified = false,
      @JsonKey(fromJson: _mobileVerifiedAtFromJson) this.mobileVerifiedAt,
      @JsonKey(fromJson: _coerceUserVerifiedBool) this.userVerified = false,
      @JsonKey(
          readValue: _readUserVerifiedValue, fromJson: _coerceUserVerifiedBool)
      this.isVerified = false,
      @JsonKey(
          readValue: _readVerificationStatusValue,
          fromJson: _verificationStatusFromJson)
      this.verificationStatus = 'unverified',
      @JsonKey(fromJson: _coerceUserVerifiedBool) this.canPostJobs = false})
      : _experiences = experiences,
        _educations = educations;

  factory _$UserAppImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserAppImplFromJson(json);

  @override
  @JsonKey()
  final String email;
  @override
  @JsonKey()
  final String name;
  @override
  @JsonKey()
  final String id;
  @override
  @JsonKey()
  final String photoURL;
  @override
  @JsonKey()
  final String coverImageUrl;
  @override
  @JsonKey()
  final String department;
  @override
  @JsonKey()
  final String batch;
  @override
  @JsonKey()
  final String degree;
  @override
  @JsonKey(readValue: _readInstituteId, fromJson: _instituteIdFromJson)
  final String instituteId;
  @override
  @JsonKey()
  final String mobile;
  @override
  @JsonKey()
  final String designation;
  @override
  @JsonKey()
  final String company;
  @override
  @JsonKey()
  final String city;
  @override
  @JsonKey()
  final String state;
  @override
  @JsonKey()
  final String country;
  @override
  @JsonKey()
  final String headline;
  @override
  @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
  final String skills;
  @override
  @JsonKey()
  final String linkedin;
  final List<ProfileExperience> _experiences;
  @override
  @JsonKey(
      fromJson: ProfileExperience.listFromJson,
      toJson: ProfileExperience.listToJson)
  List<ProfileExperience> get experiences {
    if (_experiences is EqualUnmodifiableListView) return _experiences;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_experiences);
  }

  final List<ProfileEducation> _educations;
  @override
  @JsonKey(
      fromJson: ProfileEducation.listFromJson,
      toJson: ProfileEducation.listToJson)
  List<ProfileEducation> get educations {
    if (_educations is EqualUnmodifiableListView) return _educations;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_educations);
  }

  @override
  @JsonKey(fromJson: _roleFromJson)
  final String role;
  @override
  @JsonKey()
  final bool profileCompleted;
  @override
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  final bool emailVerified;
  @override
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  final bool mobileVerified;
  @override
  @JsonKey(fromJson: _mobileVerifiedAtFromJson)
  final DateTime? mobileVerifiedAt;
  @override
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  final bool userVerified;
  @override
  @JsonKey(readValue: _readUserVerifiedValue, fromJson: _coerceUserVerifiedBool)
  final bool isVerified;
  @override
  @JsonKey(
      readValue: _readVerificationStatusValue,
      fromJson: _verificationStatusFromJson)
  final String verificationStatus;
  @override
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  final bool canPostJobs;

  @override
  String toString() {
    return 'UserApp(email: $email, name: $name, id: $id, photoURL: $photoURL, coverImageUrl: $coverImageUrl, department: $department, batch: $batch, degree: $degree, instituteId: $instituteId, mobile: $mobile, designation: $designation, company: $company, city: $city, state: $state, country: $country, headline: $headline, skills: $skills, linkedin: $linkedin, experiences: $experiences, educations: $educations, role: $role, profileCompleted: $profileCompleted, emailVerified: $emailVerified, mobileVerified: $mobileVerified, mobileVerifiedAt: $mobileVerifiedAt, userVerified: $userVerified, isVerified: $isVerified, verificationStatus: $verificationStatus, canPostJobs: $canPostJobs)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserAppImpl &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.photoURL, photoURL) ||
                other.photoURL == photoURL) &&
            (identical(other.coverImageUrl, coverImageUrl) ||
                other.coverImageUrl == coverImageUrl) &&
            (identical(other.department, department) ||
                other.department == department) &&
            (identical(other.batch, batch) || other.batch == batch) &&
            (identical(other.degree, degree) || other.degree == degree) &&
            (identical(other.instituteId, instituteId) ||
                other.instituteId == instituteId) &&
            (identical(other.mobile, mobile) || other.mobile == mobile) &&
            (identical(other.designation, designation) ||
                other.designation == designation) &&
            (identical(other.company, company) || other.company == company) &&
            (identical(other.city, city) || other.city == city) &&
            (identical(other.state, state) || other.state == state) &&
            (identical(other.country, country) || other.country == country) &&
            (identical(other.headline, headline) ||
                other.headline == headline) &&
            (identical(other.skills, skills) || other.skills == skills) &&
            (identical(other.linkedin, linkedin) ||
                other.linkedin == linkedin) &&
            const DeepCollectionEquality()
                .equals(other._experiences, _experiences) &&
            const DeepCollectionEquality()
                .equals(other._educations, _educations) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.profileCompleted, profileCompleted) ||
                other.profileCompleted == profileCompleted) &&
            (identical(other.emailVerified, emailVerified) ||
                other.emailVerified == emailVerified) &&
            (identical(other.mobileVerified, mobileVerified) ||
                other.mobileVerified == mobileVerified) &&
            (identical(other.mobileVerifiedAt, mobileVerifiedAt) ||
                other.mobileVerifiedAt == mobileVerifiedAt) &&
            (identical(other.userVerified, userVerified) ||
                other.userVerified == userVerified) &&
            (identical(other.isVerified, isVerified) ||
                other.isVerified == isVerified) &&
            (identical(other.verificationStatus, verificationStatus) ||
                other.verificationStatus == verificationStatus) &&
            (identical(other.canPostJobs, canPostJobs) ||
                other.canPostJobs == canPostJobs));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        email,
        name,
        id,
        photoURL,
        coverImageUrl,
        department,
        batch,
        degree,
        instituteId,
        mobile,
        designation,
        company,
        city,
        state,
        country,
        headline,
        skills,
        linkedin,
        const DeepCollectionEquality().hash(_experiences),
        const DeepCollectionEquality().hash(_educations),
        role,
        profileCompleted,
        emailVerified,
        mobileVerified,
        mobileVerifiedAt,
        userVerified,
        isVerified,
        verificationStatus,
        canPostJobs
      ]);

  /// Create a copy of UserApp
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserAppImplCopyWith<_$UserAppImpl> get copyWith =>
      __$$UserAppImplCopyWithImpl<_$UserAppImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserAppImplToJson(
      this,
    );
  }
}

abstract class _UserApp implements UserApp {
  const factory _UserApp(
      {final String email,
      final String name,
      final String id,
      final String photoURL,
      final String coverImageUrl,
      final String department,
      final String batch,
      final String degree,
      @JsonKey(readValue: _readInstituteId, fromJson: _instituteIdFromJson)
      final String instituteId,
      final String mobile,
      final String designation,
      final String company,
      final String city,
      final String state,
      final String country,
      final String headline,
      @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
      final String skills,
      final String linkedin,
      @JsonKey(
          fromJson: ProfileExperience.listFromJson,
          toJson: ProfileExperience.listToJson)
      final List<ProfileExperience> experiences,
      @JsonKey(
          fromJson: ProfileEducation.listFromJson,
          toJson: ProfileEducation.listToJson)
      final List<ProfileEducation> educations,
      @JsonKey(fromJson: _roleFromJson) final String role,
      final bool profileCompleted,
      @JsonKey(fromJson: _coerceUserVerifiedBool) final bool emailVerified,
      @JsonKey(fromJson: _coerceUserVerifiedBool) final bool mobileVerified,
      @JsonKey(fromJson: _mobileVerifiedAtFromJson)
      final DateTime? mobileVerifiedAt,
      @JsonKey(fromJson: _coerceUserVerifiedBool) final bool userVerified,
      @JsonKey(
          readValue: _readUserVerifiedValue, fromJson: _coerceUserVerifiedBool)
      final bool isVerified,
      @JsonKey(
          readValue: _readVerificationStatusValue,
          fromJson: _verificationStatusFromJson)
      final String verificationStatus,
      @JsonKey(fromJson: _coerceUserVerifiedBool)
      final bool canPostJobs}) = _$UserAppImpl;

  factory _UserApp.fromJson(Map<String, dynamic> json) = _$UserAppImpl.fromJson;

  @override
  String get email;
  @override
  String get name;
  @override
  String get id;
  @override
  String get photoURL;
  @override
  String get coverImageUrl;
  @override
  String get department;
  @override
  String get batch;
  @override
  String get degree;
  @override
  @JsonKey(readValue: _readInstituteId, fromJson: _instituteIdFromJson)
  String get instituteId;
  @override
  String get mobile;
  @override
  String get designation;
  @override
  String get company;
  @override
  String get city;
  @override
  String get state;
  @override
  String get country;
  @override
  String get headline;
  @override
  @JsonKey(fromJson: _skillsFromJson, toJson: _skillsToJson)
  String get skills;
  @override
  String get linkedin;
  @override
  @JsonKey(
      fromJson: ProfileExperience.listFromJson,
      toJson: ProfileExperience.listToJson)
  List<ProfileExperience> get experiences;
  @override
  @JsonKey(
      fromJson: ProfileEducation.listFromJson,
      toJson: ProfileEducation.listToJson)
  List<ProfileEducation> get educations;
  @override
  @JsonKey(fromJson: _roleFromJson)
  String get role;
  @override
  bool get profileCompleted;
  @override
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  bool get emailVerified;
  @override
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  bool get mobileVerified;
  @override
  @JsonKey(fromJson: _mobileVerifiedAtFromJson)
  DateTime? get mobileVerifiedAt;
  @override
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  bool get userVerified;
  @override
  @JsonKey(readValue: _readUserVerifiedValue, fromJson: _coerceUserVerifiedBool)
  bool get isVerified;
  @override
  @JsonKey(
      readValue: _readVerificationStatusValue,
      fromJson: _verificationStatusFromJson)
  String get verificationStatus;
  @override
  @JsonKey(fromJson: _coerceUserVerifiedBool)
  bool get canPostJobs;

  /// Create a copy of UserApp
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserAppImplCopyWith<_$UserAppImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
