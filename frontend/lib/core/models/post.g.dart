// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'post.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PostAuthor _$PostAuthorFromJson(Map<String, dynamic> json) => PostAuthor(
  id: (json['id'] as num).toInt(),
  firstName: json['first_name'] as String,
  lastName: json['last_name'] as String,
  graduationYear: (json['graduation_year'] as num).toInt(),
  avatarUrl: json['avatar_url'] as String?,
);

Map<String, dynamic> _$PostAuthorToJson(PostAuthor instance) =>
    <String, dynamic>{
      'id': instance.id,
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'graduation_year': instance.graduationYear,
      'avatar_url': instance.avatarUrl,
    };

Post _$PostFromJson(Map<String, dynamic> json) => Post(
  id: (json['id'] as num).toInt(),
  userId: (json['user_id'] as num).toInt(),
  content: json['content'] as String,
  imageUrl: json['image_url'] as String?,
  scope: json['scope'] as String,
  createdAt: json['created_at'] as String,
  author: json['author'] == null
      ? null
      : PostAuthor.fromJson(json['author'] as Map<String, dynamic>),
);

Map<String, dynamic> _$PostToJson(Post instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'content': instance.content,
  'image_url': instance.imageUrl,
  'scope': instance.scope,
  'created_at': instance.createdAt,
  'author': instance.author,
};
