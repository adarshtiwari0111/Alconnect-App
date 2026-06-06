/// Feature-local user model used by auth/profile flows.
class UserApp {
  const UserApp({
    this.email = '',
    this.name = '',
    this.id = '',
    this.photoURL = '',
    this.department = '',
    this.batch = '',
    this.degree = '',
    this.instituteId = '',
    this.mobile = '',
    this.designation = '',
    this.company = '',
    this.city = '',
    this.state = '',
    this.country = '',
    this.headline = '',
    this.skills = '',
    this.linkedin = '',
    this.role = '',
    this.profileCompleted = false,
  });

  final String email;
  final String name;
  final String id;
  final String photoURL;
  final String department;
  final String batch;
  final String degree;
  final String instituteId;
  final String mobile;
  final String designation;
  final String company;
  final String city;
  final String state;
  final String country;
  final String headline;
  final String skills;
  final String linkedin;
  final String role;
  final bool profileCompleted;

  factory UserApp.fromJson(Map<String, dynamic> json) {
    return UserApp(
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      id: json['id'] as String? ?? '',
      photoURL: json['photoURL'] as String? ?? '',
      department: json['department'] as String? ?? '',
      batch: json['batch'] as String? ?? '',
      degree: json['degree'] as String? ?? '',
      instituteId: json['instituteId'] as String? ?? '',
      mobile: json['mobile'] as String? ?? '',
      designation: json['designation'] as String? ?? '',
      company: json['company'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      country: json['country'] as String? ?? '',
      headline: json['headline'] as String? ?? '',
      skills: json['skills'] as String? ?? '',
      linkedin: json['linkedin'] as String? ?? '',
      role: json['role'] as String? ?? '',
      profileCompleted: json['profileCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'name': name,
      'id': id,
      'photoURL': photoURL,
      'department': department,
      'batch': batch,
      'degree': degree,
      'instituteId': instituteId,
      'mobile': mobile,
      'designation': designation,
      'company': company,
      'city': city,
      'state': state,
      'country': country,
      'headline': headline,
      'skills': skills,
      'linkedin': linkedin,
      'role': role,
      'profileCompleted': profileCompleted,
    };
  }

  UserApp copyWith({
    String? email,
    String? name,
    String? id,
    String? photoURL,
    String? department,
    String? batch,
    String? degree,
    String? instituteId,
    String? mobile,
    String? designation,
    String? company,
    String? city,
    String? state,
    String? country,
    String? headline,
    String? skills,
    String? linkedin,
    String? role,
    bool? profileCompleted,
  }) {
    return UserApp(
      email: email ?? this.email,
      name: name ?? this.name,
      id: id ?? this.id,
      photoURL: photoURL ?? this.photoURL,
      department: department ?? this.department,
      batch: batch ?? this.batch,
      degree: degree ?? this.degree,
      instituteId: instituteId ?? this.instituteId,
      mobile: mobile ?? this.mobile,
      designation: designation ?? this.designation,
      company: company ?? this.company,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      headline: headline ?? this.headline,
      skills: skills ?? this.skills,
      linkedin: linkedin ?? this.linkedin,
      role: role ?? this.role,
      profileCompleted: profileCompleted ?? this.profileCompleted,
    );
  }
}
