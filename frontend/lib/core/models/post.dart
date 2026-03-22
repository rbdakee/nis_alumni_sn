import 'package:json_annotation/json_annotation.dart';

part 'post.g.dart';

@JsonSerializable()
class PostAuthor {
  final int id;
  @JsonKey(name: 'first_name')
  final String firstName;
  @JsonKey(name: 'last_name')
  final String lastName;
  @JsonKey(name: 'graduation_year')
  final int graduationYear;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;

  const PostAuthor({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.graduationYear,
    this.avatarUrl,
  });

  factory PostAuthor.fromJson(Map<String, dynamic> json) =>
      _$PostAuthorFromJson(json);
  Map<String, dynamic> toJson() => _$PostAuthorToJson(this);
}

@JsonSerializable()
class Post {
  final int id;
  @JsonKey(name: 'user_id')
  final int userId;
  final String content;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  final String scope;
  @JsonKey(name: 'created_at')
  final String createdAt;
  final PostAuthor? author;

  const Post({
    required this.id,
    required this.userId,
    required this.content,
    this.imageUrl,
    required this.scope,
    required this.createdAt,
    this.author,
  });

  factory Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);
  Map<String, dynamic> toJson() => _$PostToJson(this);
}
