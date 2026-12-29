// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'artist.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Artist _$ArtistFromJson(Map<String, dynamic> json) => _Artist(
  id: readId(json['_id']),
  name: readString(json['name']),
  title: json['title'] == null ? '' : readString(json['title']),
  image: json['image'] == null ? '' : readString(json['image']),
);
