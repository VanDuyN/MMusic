// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Album _$AlbumFromJson(Map<String, dynamic> json) => _Album(
  id: readId(json['_id']),
  name: readString(json['name']),
  title: json['title'] == null ? '' : readString(json['title']),
  image: json['image'] == null ? '' : readString(json['image']),
  artistId: json['idAtrist'] == null ? '' : readString(json['idAtrist']),
  songIds: json['song'] == null
      ? const <String>[]
      : readStringList(json['song']),
  plays: json['plays'] == null ? 0 : readCount(json['plays']),
);
