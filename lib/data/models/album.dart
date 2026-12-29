import 'package:mmusic/data/models/json_read.dart';

class Album {
  const Album({
    required this.id,
    required this.name,
    this.title = '',
    this.image = '',
    this.artistId = '',
    this.artistName = '',
    this.songIds = const [],
  });

  /// `idAtrist` is spelled this way in the API.
  factory Album.fromJson(Map<String, dynamic> json) => Album(
    id: readId(json),
    name: readString(json, 'name'),
    title: readString(json, 'title'),
    image: readString(json, 'image'),
    artistId: readString(json, 'idAtrist'),
    songIds: readStringList(json, 'song'),
  );

  final String id;
  final String name;
  final String title;
  final String image;
  final String artistId;

  /// Not part of the API response; filled in by the catalogue repository.
  final String artistName;
  final List<String> songIds;

  Album withArtistName(String value) => Album(
    id: id,
    name: name,
    title: title,
    image: image,
    artistId: artistId,
    artistName: value,
    songIds: songIds,
  );
}
