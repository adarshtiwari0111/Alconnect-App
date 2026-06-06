// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PostModelImpl _$$PostModelImplFromJson(Map<String, dynamic> json) =>
    _$PostModelImpl(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: json['userId'] as String? ?? "",
      username: json['username'] as String? ?? "",
      userPhotoUrl: json['userPhotoUrl'] as String? ?? "",
      headline: json['headline'] as String? ?? "",
      description: json['description'] as String? ?? "",
      postImages: (json['postImages'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
      likes: (json['likes'] as num?)?.toInt() ?? 0,
      loves: (json['loves'] as num?)?.toInt() ?? 0,
      claps: (json['claps'] as num?)?.toInt() ?? 0,
      totalComments: (json['totalComments'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      currentUserReaction: json['currentUserReaction'] as String?,
    );

Map<String, dynamic> _$$PostModelImplToJson(_$PostModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'username': instance.username,
      'userPhotoUrl': instance.userPhotoUrl,
      'headline': instance.headline,
      'description': instance.description,
      'postImages': instance.postImages,
      'tags': instance.tags,
      'likes': instance.likes,
      'loves': instance.loves,
      'claps': instance.claps,
      'totalComments': instance.totalComments,
      'createdAt': instance.createdAt?.toIso8601String(),
      'currentUserReaction': instance.currentUserReaction,
    };
