// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  email: readString(json['email']),
  name: json['name'] == null ? '' : readString(json['name']),
  image: json['image'] == null ? '' : readString(json['image']),
);
