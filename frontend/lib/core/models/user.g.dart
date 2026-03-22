// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

User _$UserFromJson(Map<String, dynamic> json) => User(
  id: (json['id'] as num).toInt(),
  iin: json['iin'] as String,
  firstName: json['first_name'] as String,
  lastName: json['last_name'] as String,
  middleName: json['middle_name'] as String?,
  graduationYear: (json['graduation_year'] as num).toInt(),
  classLetter: json['class_letter'] as String?,
  email: json['email'] as String?,
  phone: json['phone'] as String?,
  whatsapp: json['whatsapp'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  currentCity: json['current_city'] as String?,
  currentCountry: json['current_country'] as String?,
  bio: json['bio'] as String?,
  salaryRangeMin: (json['salary_range_min'] as num?)?.toInt(),
  salaryRangeMax: (json['salary_range_max'] as num?)?.toInt(),
  linkedinUrl: json['linkedin_url'] as String?,
  telegram: json['telegram'] as String?,
  instagram: json['instagram'] as String?,
  role: json['role'] as String,
  isActive: json['is_active'] as bool,
);

Map<String, dynamic> _$UserToJson(User instance) => <String, dynamic>{
  'id': instance.id,
  'iin': instance.iin,
  'first_name': instance.firstName,
  'last_name': instance.lastName,
  'middle_name': instance.middleName,
  'graduation_year': instance.graduationYear,
  'class_letter': instance.classLetter,
  'email': instance.email,
  'phone': instance.phone,
  'whatsapp': instance.whatsapp,
  'avatar_url': instance.avatarUrl,
  'current_city': instance.currentCity,
  'current_country': instance.currentCountry,
  'bio': instance.bio,
  'salary_range_min': instance.salaryRangeMin,
  'salary_range_max': instance.salaryRangeMax,
  'linkedin_url': instance.linkedinUrl,
  'telegram': instance.telegram,
  'instagram': instance.instagram,
  'role': instance.role,
  'is_active': instance.isActive,
};
