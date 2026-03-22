import 'package:json_annotation/json_annotation.dart';

part 'contact_request.g.dart';

@JsonSerializable()
class ContactBrief {
  final int id;
  @JsonKey(name: 'first_name')
  final String firstName;
  @JsonKey(name: 'last_name')
  final String lastName;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @JsonKey(name: 'graduation_year')
  final int? graduationYear;

  const ContactBrief({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.avatarUrl,
    this.graduationYear,
  });

  String get fullName => '$firstName $lastName';

  factory ContactBrief.fromJson(Map<String, dynamic> json) =>
      _$ContactBriefFromJson(json);
  Map<String, dynamic> toJson() => _$ContactBriefToJson(this);
}

@JsonSerializable()
class ContactRequest {
  final int id;
  @JsonKey(name: 'from_user_id')
  final int fromUserId;
  @JsonKey(name: 'to_user_id')
  final int? toUserId;
  final String category;
  final String subject;
  final String message;
  final String status;
  @JsonKey(name: 'created_at')
  final String createdAt;
  final ContactBrief? sender;
  final ContactBrief? recipient;

  const ContactRequest({
    required this.id,
    required this.fromUserId,
    this.toUserId,
    required this.category,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
    this.sender,
    this.recipient,
  });

  factory ContactRequest.fromJson(Map<String, dynamic> json) =>
      _$ContactRequestFromJson(json);
  Map<String, dynamic> toJson() => _$ContactRequestToJson(this);
}
