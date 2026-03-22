import 'package:json_annotation/json_annotation.dart';

part 'donation.g.dart';

@JsonSerializable()
class CampaignAuthor {
  final int id;
  @JsonKey(name: 'first_name')
  final String firstName;
  @JsonKey(name: 'last_name')
  final String lastName;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @JsonKey(name: 'graduation_year')
  final int? graduationYear;

  const CampaignAuthor({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.avatarUrl,
    this.graduationYear,
  });

  String get fullName => '$firstName $lastName';

  factory CampaignAuthor.fromJson(Map<String, dynamic> json) =>
      _$CampaignAuthorFromJson(json);
  Map<String, dynamic> toJson() => _$CampaignAuthorToJson(this);
}

@JsonSerializable()
class DonationReport {
  final int id;
  @JsonKey(name: 'campaign_id')
  final int campaignId;
  final String title;
  final int amount;
  final String? description;
  @JsonKey(name: 'receipt_url')
  final String? receiptUrl;
  @JsonKey(name: 'created_at')
  final String createdAt;

  const DonationReport({
    required this.id,
    required this.campaignId,
    required this.title,
    required this.amount,
    this.description,
    this.receiptUrl,
    required this.createdAt,
  });

  factory DonationReport.fromJson(Map<String, dynamic> json) =>
      _$DonationReportFromJson(json);
  Map<String, dynamic> toJson() => _$DonationReportToJson(this);
}

@JsonSerializable()
class DonationCampaign {
  final int id;
  final String type;
  @JsonKey(name: 'author_id')
  final int? authorId;
  @JsonKey(name: 'school_id')
  final int? schoolId;
  final String title;
  final String description;
  @JsonKey(name: 'goal_amount')
  final int goalAmount;
  @JsonKey(name: 'collected_amount')
  final int collectedAmount;
  @JsonKey(name: 'kaspi_qr_url')
  final String? kaspiQrUrl;
  @JsonKey(name: 'bank_requisites')
  final String? bankRequisites;
  final String status;
  @JsonKey(name: 'created_at')
  final String createdAt;
  final CampaignAuthor? author;
  final List<DonationReport>? reports;

  const DonationCampaign({
    required this.id,
    required this.type,
    this.authorId,
    this.schoolId,
    required this.title,
    required this.description,
    required this.goalAmount,
    required this.collectedAmount,
    this.kaspiQrUrl,
    this.bankRequisites,
    required this.status,
    required this.createdAt,
    this.author,
    this.reports,
  });

  double get progress =>
      goalAmount > 0 ? (collectedAmount / goalAmount).clamp(0.0, 1.0) : 0.0;

  int get progressPercent => (progress * 100).round();

  factory DonationCampaign.fromJson(Map<String, dynamic> json) =>
      _$DonationCampaignFromJson(json);
  Map<String, dynamic> toJson() => _$DonationCampaignToJson(this);
}

@JsonSerializable()
class Donation {
  final int id;
  @JsonKey(name: 'user_id')
  final int userId;
  @JsonKey(name: 'campaign_id')
  final int campaignId;
  final int amount;
  @JsonKey(name: 'receipt_url')
  final String? receiptUrl;
  final String status;
  @JsonKey(name: 'created_at')
  final String createdAt;

  const Donation({
    required this.id,
    required this.userId,
    required this.campaignId,
    required this.amount,
    this.receiptUrl,
    required this.status,
    required this.createdAt,
  });

  factory Donation.fromJson(Map<String, dynamic> json) =>
      _$DonationFromJson(json);
  Map<String, dynamic> toJson() => _$DonationToJson(this);
}
