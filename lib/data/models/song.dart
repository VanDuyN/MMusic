import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mmusic/data/models/json_read.dart';

part 'song.freezed.dart';
part 'song.g.dart';

/// `idAtrist`, `idCastegory` and `lirics` are spelled this way in the API.
@freezed
abstract class Song with _$Song {
  const factory Song({
    @JsonKey(name: '_id', fromJson: readId) required String id,
    @JsonKey(fromJson: readString) required String name,

    /// Path or URL of the audio file.
    @JsonKey(name: 'song', fromJson: readString) required String audio,
    @JsonKey(fromJson: readString) @Default('') String image,
    @JsonKey(name: 'lirics', fromJson: readString) @Default('') String lyrics,

    /// The lyrics as an LRC text, with the time of each line. Often empty.
    @JsonKey(fromJson: readString) @Default('') String syncedLyrics,
    @JsonKey(name: 'idAtrist', fromJson: readStringList)
    @Default(<String>[])
    List<String> artistIds,
    @JsonKey(name: 'idCastegory', fromJson: readStringList)
    @Default(<String>[])
    List<String> categoryIds,

    /// Display name of all artists, for example "An, Bình". Not part of the API
    /// response; filled in by the catalogue repository.
    @JsonKey(includeFromJson: false) @Default('') String artistName,
  }) = _Song;

  factory Song.fromJson(Map<String, dynamic> json) => _$SongFromJson(json);
}
