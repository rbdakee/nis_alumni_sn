// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'education.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Education _$EducationFromJson(Map<String, dynamic> json) => Education(
  id: (json['id'] as num).toInt(),
  userId: (json['user_id'] as num).toInt(),
  degree: json['degree'] as String,
  university: json['university'] as String,
  major: json['major'] as String?,
  country: json['country'] as String?,
  startYear: (json['start_year'] as num?)?.toInt(),
  endYear: (json['end_year'] as num?)?.toInt(),
  isCurrent: json['is_current'] as bool,
);

Map<String, dynamic> _$EducationToJson(Education instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'degree': instance.degree,
  'university': instance.university,
  'major': instance.major,
  'country': instance.country,
  'start_year': instance.startYear,
  'end_year': instance.endYear,
  'is_current': instance.isCurrent,
};
