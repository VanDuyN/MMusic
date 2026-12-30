// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playlist.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Playlist _$PlaylistFromJson(Map<String, dynamic> json) => _Playlist(
  id: readId(json['_id']),
  name: readString(json['name']),
  songIds: json['songs'] == null
      ? const <String>[]
      : readStringList(json['songs']),
  shareCode: readOptionalString(json['shareCode']),
);
