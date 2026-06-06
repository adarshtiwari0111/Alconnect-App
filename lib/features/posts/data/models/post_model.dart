/// Feature-local post model for feed and post-detail rendering.
class PostModel {
  const PostModel({
    this.id = 0,
    this.userId = '',
    this.username = '',
    this.userPhotoUrl = '',
    this.headline = '',
    this.description = '',
    this.postImages = const [],
    this.tags = const [],
    this.likes = 0,
    this.loves = 0,
    this.claps = 0,
    this.totalComments = 0,
    this.createdAt,
  });

  final int id;
  final String userId;
  final String username;
  final String userPhotoUrl;
  final String headline;
  final String description;
  final List<String> postImages;
  final List<String> tags;
  final int likes;
  final int loves;
  final int claps;
  final int totalComments;
  final DateTime? createdAt;

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: json['userId'] as String? ?? '',
      username: json['username'] as String? ?? '',
      userPhotoUrl: json['userPhotoUrl'] as String? ?? '',
      headline: json['headline'] as String? ?? '',
      description: json['description'] as String? ?? '',
      postImages: (json['postImages'] as List<dynamic>?)
              ?.map((item) => item as String)
              .toList() ??
          const [],
      tags: (json['tags'] as List<dynamic>?)
              ?.map((item) => item as String)
              .toList() ??
          const [],
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      loves: (json['loves'] as num?)?.toInt() ?? 0,
      claps: (json['claps'] as num?)?.toInt() ?? 0,
      totalComments: (json['totalComments'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] is String
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'username': username,
      'userPhotoUrl': userPhotoUrl,
      'headline': headline,
      'description': description,
      'postImages': postImages,
      'tags': tags,
      'likes': likes,
      'loves': loves,
      'claps': claps,
      'totalComments': totalComments,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
