import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mmusic/data/models/json_read.dart';

part 'playlist.freezed.dart';
part 'playlist.g.dart';

/// A list of songs made by the user.
@freezed
abstract class Playlist with _$Playlist {
  const factory Playlist({
    @JsonKey(name: '_id', fromJson: readId) required String id,
    @JsonKey(fromJson: readString) required String name,

    /// In the order they were added.
    @JsonKey(name: 'songs', fromJson: readStringList)
    @Default(<String>[])
    List<String> songIds,
  }) = _Playlist;

  factory Playlist.fromJson(Map<String, dynamic> json) =>
      _$PlaylistFromJson(json);
}
