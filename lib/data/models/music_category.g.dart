// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'music_category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MusicCategory _$MusicCategoryFromJson(Map<String, dynamic> json) =>
    _MusicCategory(
      id: readId(json['_id']),
      name: readString(json['name']),
      title: json['title'] == null ? '' : readString(json['title']),
      image: json['image'] == null ? '' : readString(json['image']),
    );
