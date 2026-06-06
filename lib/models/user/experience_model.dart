class Experience {
  const Experience({
    required this.company,
    required this.title,
    required this.location,
    required this.startDate,
    this.endDate,
    this.description,
  });

  final String company;
  final String title;
  final String location;
  final String startDate;
  final String? endDate;
  final String? description;

  Experience copyWith({
    String? company,
    String? title,
    String? location,
    String? startDate,
    String? endDate,
    String? description,
  }) {
    return Experience(
      company: company ?? this.company,
      title: title ?? this.title,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      description: description ?? this.description,
    );
  }

  factory Experience.fromJson(Map<String, dynamic> json) {
    return Experience(
      company: (json['company'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      startDate: (json['startDate'] ?? '').toString(),
      endDate: json['endDate']?.toString(),
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'company': company,
      'title': title,
      'location': location,
      'startDate': startDate,
      'endDate': endDate,
      'description': description,
    };
  }
}
