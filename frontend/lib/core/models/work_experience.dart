import 'package:json_annotation/json_annotation.dart';

part 'work_experience.g.dart';

@JsonSerializable()
class WorkExperience {
  final int id;
  @JsonKey(name: 'user_id')
  final int userId;
  final String company;
  @JsonKey(name: 'job_title')
  final String jobTitle;
  final String? country;
  @JsonKey(name: 'start_date')
  final String? startDate;
  @JsonKey(name: 'end_date')
  final String? endDate;
  @JsonKey(name: 'is_current')
  final bool isCurrent;

  const WorkExperience({
    required this.id,
    required this.userId,
    required this.company,
    required this.jobTitle,
    this.country,
    this.startDate,
    this.endDate,
    required this.isCurrent,
  });

  factory WorkExperience.fromJson(Map<String, dynamic> json) =>
      _$WorkExperienceFromJson(json);
  Map<String, dynamic> toJson() => _$WorkExperienceToJson(this);
}
