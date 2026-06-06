class Education {
  const Education({
    required this.school,
    required this.degree,
    required this.fieldOfStudy,
    required this.startDate,
    this.endDate,
    this.description,
  });

  final String school;
  final String degree;
  final String fieldOfStudy;
  final String startDate;
  final String? endDate;
  final String? description;

  Education copyWith({
    String? school,
    String? degree,
    String? fieldOfStudy,
    String? startDate,
    String? endDate,
    String? description,
  }) {
    return Education(
      school: school ?? this.school,
      degree: degree ?? this.degree,
      fieldOfStudy: fieldOfStudy ?? this.fieldOfStudy,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      description: description ?? this.description,
    );
  }

  factory Education.fromJson(Map<String, dynamic> json) {
    return Education(
      school: (json['school'] ?? '').toString(),
      degree: (json['degree'] ?? '').toString(),
      fieldOfStudy: (json['fieldOfStudy'] ?? '').toString(),
      startDate: (json['startDate'] ?? '').toString(),
      endDate: json['endDate']?.toString(),
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'school': school,
      'degree': degree,
      'fieldOfStudy': fieldOfStudy,
      'startDate': startDate,
      'endDate': endDate,
      'description': description,
    };
  }
}
