import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mmusic/data/models/json_read.dart';

part 'album.freezed.dart';
part 'album.g.dart';

/// `idAtrist` is spelled this way in the API.
@freezed
abstract class Album with _$Album {
  const factory Album({
    @JsonKey(name: '_id', fromJson: readId) required String id,
    @JsonKey(fromJson: readString) required String name,
    @JsonKey(fromJson: readString) @Default('') String title,
    @JsonKey(fromJson: readString) @Default('') String image,
    @JsonKey(name: 'idAtrist', fromJson: readString)
    @Default('')
    String artistId,
    @JsonKey(name: 'song', fromJson: readStringList)
    @Default(<String>[])
    List<String> songIds,

    /// How often its songs were listened to, by everyone.
    @JsonKey(fromJson: readCount) @Default(0) int plays,

    /// Not part of the API response; filled in by the catalogue repository.
    @JsonKey(includeFromJson: false) @Default('') String artistName,
  }) = _Album;

  factory Album.fromJson(Map<String, dynamic> json) => _$AlbumFromJson(json);
}
