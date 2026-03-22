// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'donation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CampaignAuthor _$CampaignAuthorFromJson(Map<String, dynamic> json) =>
    CampaignAuthor(
      id: (json['id'] as num).toInt(),
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      graduationYear: (json['graduation_year'] as num?)?.toInt(),
    );

Map<String, dynamic> _$CampaignAuthorToJson(CampaignAuthor instance) =>
    <String, dynamic>{
      'id': instance.id,
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'avatar_url': instance.avatarUrl,
      'graduation_year': instance.graduationYear,
    };

DonationReport _$DonationReportFromJson(Map<String, dynamic> json) =>
    DonationReport(
      id: (json['id'] as num).toInt(),
      campaignId: (json['campaign_id'] as num).toInt(),
      title: json['title'] as String,
      amount: (json['amount'] as num).toInt(),
      description: json['description'] as String?,
      receiptUrl: json['receipt_url'] as String?,
      createdAt: json['created_at'] as String,
    );

Map<String, dynamic> _$DonationReportToJson(DonationReport instance) =>
    <String, dynamic>{
      'id': instance.id,
      'campaign_id': instance.campaignId,
      'title': instance.title,
      'amount': instance.amount,
      'description': instance.description,
      'receipt_url': instance.receiptUrl,
      'created_at': instance.createdAt,
    };

DonationCampaign _$DonationCampaignFromJson(Map<String, dynamic> json) =>
    DonationCampaign(
      id: (json['id'] as num).toInt(),
      type: json['type'] as String,
      authorId: (json['author_id'] as num?)?.toInt(),
      schoolId: (json['school_id'] as num?)?.toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      goalAmount: (json['goal_amount'] as num).toInt(),
      collectedAmount: (json['collected_amount'] as num).toInt(),
      kaspiQrUrl: json['kaspi_qr_url'] as String?,
      bankRequisites: json['bank_requisites'] as String?,
      status: json['status'] as String,
      createdAt: json['created_at'] as String,
      author: json['author'] == null
          ? null
          : CampaignAuthor.fromJson(json['author'] as Map<String, dynamic>),
      reports: (json['reports'] as List<dynamic>?)
          ?.map((e) => DonationReport.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$DonationCampaignToJson(DonationCampaign instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'author_id': instance.authorId,
      'school_id': instance.schoolId,
      'title': instance.title,
      'description': instance.description,
      'goal_amount': instance.goalAmount,
      'collected_amount': instance.collectedAmount,
      'kaspi_qr_url': instance.kaspiQrUrl,
      'bank_requisites': instance.bankRequisites,
      'status': instance.status,
      'created_at': instance.createdAt,
      'author': instance.author,
      'reports': instance.reports,
    };

Donation _$DonationFromJson(Map<String, dynamic> json) => Donation(
  id: (json['id'] as num).toInt(),
  userId: (json['user_id'] as num).toInt(),
  campaignId: (json['campaign_id'] as num).toInt(),
  amount: (json['amount'] as num).toInt(),
  receiptUrl: json['receipt_url'] as String?,
  status: json['status'] as String,
  createdAt: json['created_at'] as String,
);

Map<String, dynamic> _$DonationToJson(Donation instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'campaign_id': instance.campaignId,
  'amount': instance.amount,
  'receipt_url': instance.receiptUrl,
  'status': instance.status,
  'created_at': instance.createdAt,
};
