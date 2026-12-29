import 'package:mmusic/data/models/json_read.dart';

class Song {
  const Song({
    required this.id,
    required this.name,
    required this.audio,
    this.image = '',
    this.lyrics = '',
    this.artistIds = const [],
    this.categoryIds = const [],
    this.artistName = '',
  });

  /// `idAtrist`, `idCastegory` and `lirics` are spelled this way in the API.
  factory Song.fromJson(Map<String, dynamic> json) => Song(
    id: readId(json),
    name: readString(json, 'name'),
    audio: readString(json, 'song'),
    image: readString(json, 'image'),
    lyrics: readString(json, 'lirics'),
    artistIds: readStringList(json, 'idAtrist'),
    categoryIds: readStringList(json, 'idCastegory'),
  );

  final String id;
  final String name;

  /// Path or URL of the audio file.
  final String audio;
  final String image;
  final String lyrics;
  final List<String> artistIds;
  final List<String> categoryIds;

  /// Display name of all artists, for example "An, Bình". Not part of the API
  /// response; filled in by the catalogue repository.
  final String artistName;

  Song withArtistName(String value) => Song(
    id: id,
    name: name,
    audio: audio,
    image: image,
    lyrics: lyrics,
    artistIds: artistIds,
    categoryIds: categoryIds,
    artistName: value,
  );
}
