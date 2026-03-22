import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

@JsonSerializable()
class Education {
  final int id;
  @JsonKey(name: 'user_id')
  final int userId;
  final String degree;
  final String university;
  final String? major;
  final String? country;
  @JsonKey(name: 'start_year')
  final int? startYear;
  @JsonKey(name: 'end_year')
  final int? endYear;
  @JsonKey(name: 'is_current')
  final bool isCurrent;

  const Education({
    required this.id,
    required this.userId,
    required this.degree,
    required this.university,
    this.major,
    this.country,
    this.startYear,
    this.endYear,
    required this.isCurrent,
  });

  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);
  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
