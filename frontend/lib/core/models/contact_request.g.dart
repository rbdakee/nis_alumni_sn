// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactBrief _$ContactBriefFromJson(Map<String, dynamic> json) => ContactBrief(
  id: (json['id'] as num).toInt(),
  firstName: json['first_name'] as String,
  lastName: json['last_name'] as String,
  avatarUrl: json['avatar_url'] as String?,
  graduationYear: (json['graduation_year'] as num?)?.toInt(),
);

Map<String, dynamic> _$ContactBriefToJson(ContactBrief instance) =>
    <String, dynamic>{
      'id': instance.id,
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'avatar_url': instance.avatarUrl,
      'graduation_year': instance.graduationYear,
    };

ContactRequest _$ContactRequestFromJson(Map<String, dynamic> json) =>
    ContactRequest(
      id: (json['id'] as num).toInt(),
      fromUserId: (json['from_user_id'] as num).toInt(),
      toUserId: (json['to_user_id'] as num?)?.toInt(),
      category: json['category'] as String,
      subject: json['subject'] as String,
      message: json['message'] as String,
      status: json['status'] as String,
      createdAt: json['created_at'] as String,
      sender: json['sender'] == null
          ? null
          : ContactBrief.fromJson(json['sender'] as Map<String, dynamic>),
      recipient: json['recipient'] == null
          ? null
          : ContactBrief.fromJson(json['recipient'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ContactRequestToJson(ContactRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'from_user_id': instance.fromUserId,
      'to_user_id': instance.toUserId,
      'category': instance.category,
      'subject': instance.subject,
      'message': instance.message,
      'status': instance.status,
      'created_at': instance.createdAt,
      'sender': instance.sender,
      'recipient': instance.recipient,
    };
