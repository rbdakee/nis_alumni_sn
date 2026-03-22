import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  final int id;
  final String iin;
  @JsonKey(name: 'first_name')
  final String firstName;
  @JsonKey(name: 'last_name')
  final String lastName;
  @JsonKey(name: 'middle_name')
  final String? middleName;
  @JsonKey(name: 'graduation_year')
  final int graduationYear;
  @JsonKey(name: 'class_letter')
  final String? classLetter;
  final String? email;
  final String? phone;
  final String? whatsapp;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @JsonKey(name: 'current_city')
  final String? currentCity;
  @JsonKey(name: 'current_country')
  final String? currentCountry;
  final String? bio;
  @JsonKey(name: 'salary_range_min')
  final int? salaryRangeMin;
  @JsonKey(name: 'salary_range_max')
  final int? salaryRangeMax;
  @JsonKey(name: 'linkedin_url')
  final String? linkedinUrl;
  final String? telegram;
  final String? instagram;
  final String role;
  @JsonKey(name: 'is_active')
  final bool isActive;

  const User({
    required this.id,
    required this.iin,
    required this.firstName,
    required this.lastName,
    this.middleName,
    required this.graduationYear,
    this.classLetter,
    this.email,
    this.phone,
    this.whatsapp,
    this.avatarUrl,
    this.currentCity,
    this.currentCountry,
    this.bio,
    this.salaryRangeMin,
    this.salaryRangeMax,
    this.linkedinUrl,
    this.telegram,
    this.instagram,
    required this.role,
    required this.isActive,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}
