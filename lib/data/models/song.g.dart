// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'song.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Song _$SongFromJson(Map<String, dynamic> json) => _Song(
  id: readId(json['_id']),
  name: readString(json['name']),
  audio: readString(json['song']),
  image: json['image'] == null ? '' : readString(json['image']),
  lyrics: json['lirics'] == null ? '' : readString(json['lirics']),
  syncedLyrics: json['syncedLyrics'] == null
      ? ''
      : readString(json['syncedLyrics']),
  artistIds: json['idAtrist'] == null
      ? const <String>[]
      : readStringList(json['idAtrist']),
  categoryIds: json['idCastegory'] == null
      ? const <String>[]
      : readStringList(json['idCastegory']),
);
