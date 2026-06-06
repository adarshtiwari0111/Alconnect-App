import 'package:freezed_annotation/freezed_annotation.dart';

part 'post_model.freezed.dart';
part 'post_model.g.dart';

@freezed
class PostModel with _$PostModel {
  const factory PostModel({
    @Default(0) int id,
    @Default("") String userId,
    @Default("") String username,
    @Default("") String userPhotoUrl,
    @Default("") String headline,
    @Default("") String description,
    @Default([]) List<String> postImages,
    @Default([]) List<String> tags,
    @Default(0) int likes,
    @Default(0) int loves,
    @Default(0) int claps,
    @Default(0) int totalComments,
    DateTime? createdAt,
    String? currentUserReaction,
  }) = _PostModel;

  factory PostModel.fromJson(Map<String, dynamic> json) =>
      _$PostModelFromJson(json);

  factory PostModel.fromApiJson(Map<String, dynamic> json) {
    final user = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : <String, dynamic>{};
    final author = json['author'] is Map<String, dynamic>
        ? json['author'] as Map<String, dynamic>
        : <String, dynamic>{};

    String readString(List<String> keys) {
      for (final key in keys) {
        final value = json[key] ?? user[key] ?? author[key];
        if (value is String) {
          final trimmed = value.trim();
          if (trimmed.isNotEmpty && trimmed.toLowerCase() != 'null') {
            return trimmed;
          }
        }
      }
      return '';
    }

    int readInt(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value is num) return value.toInt();
        if (value is String) return int.tryParse(value) ?? 0;
      }
      return 0;
    }

    DateTime? readDate(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value is String) {
          final parsed = DateTime.tryParse(value);
          if (parsed != null) return parsed;
        }
      }
      return null;
    }

    List<String> readImages() {
      final raw = json['postImages'] ?? json['images'] ?? json['assets'];
      if (raw is! List) return const [];

      return raw
          .map((item) {
            if (item is String) return item;
            if (item is Map<String, dynamic>) {
              final url = item['url'] ?? item['secure_url'] ?? item['imageUrl'];
              return url is String ? url : '';
            }
            return '';
          })
          .whereType<String>()
          .where((item) => item.trim().isNotEmpty)
          .toList();
    }

    final photo =
        readString(['userPhotoUrl', 'photoURL', 'photoUrl', 'avatar']);

    String? parseCurrentUserReaction() {
      final value = json['currentUserReaction'];
      if (value is String) {
        final trimmed = value.trim().toLowerCase();
        if (trimmed.isNotEmpty && trimmed != 'null') {
          return trimmed;
        }
      }
      return null;
    }

    String readAuthorId() {
      for (final source in [user, author]) {
        for (final key in ['userId', 'id', '_id']) {
          final value = source[key];
          if (value is String) {
            final trimmed = value.trim();
            if (trimmed.isNotEmpty && trimmed.toLowerCase() != 'null') {
              return trimmed;
            }
          }
          if (value is num) {
            return value.toString();
          }
        }
      }

      for (final key in ['userId', 'postedBy', 'authorId', 'postedById']) {
        final value = json[key];
        if (value is String) {
          final trimmed = value.trim();
          if (trimmed.isNotEmpty && trimmed.toLowerCase() != 'null') {
            return trimmed;
          }
        }
        if (value is num) {
          return value.toString();
        }
      }

      return '';
    }

    return PostModel(
      id: readInt(['id', '_id']),
      userId: readAuthorId(),
      username: readString(['username', 'name', 'userName']),
      userPhotoUrl: photo,
      headline: readString(['headline', 'designation', 'bio']),
      description: readString(['description', 'content', 'text', 'body']),
      postImages: readImages(),
      tags: (json['tags'] is List)
          ? (json['tags'] as List)
              .whereType<String>()
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList()
          : const [],
      likes: readInt(['likes', 'totalLikes']),
      loves: readInt(['loves', 'totalLoves']),
      claps: readInt(['claps', 'totalClaps']),
      totalComments: readInt(['totalComments', 'commentsCount']),
      createdAt: readDate(['createdAt', 'created_at', 'updatedAt']),
      currentUserReaction: parseCurrentUserReaction(),
    );
  }
}
