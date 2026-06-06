/// Job listing model used by jobs feed and details pages.
class Job {
  final String id;
  final String title;
  final String company;
  final String location;
  final String companyLogoUrl;
  final String? description;
  final DateTime createdAt;

  Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.companyLogoUrl,
    this.description,
    required this.createdAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      company: json['company'] ?? '',
      location: json['location'] ?? '',
      companyLogoUrl: json['companyLogoUrl'] ?? '',
      description: json['description'],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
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
    };
  }
}
