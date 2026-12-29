import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mmusic/data/models/json_read.dart';

part 'artist.freezed.dart';
part 'artist.g.dart';

@freezed
abstract class Artist with _$Artist {
  const factory Artist({
    @JsonKey(name: '_id', fromJson: readId) required String id,
    @JsonKey(fromJson: readString) required String name,
    @JsonKey(fromJson: readString) @Default('') String title,
    @JsonKey(fromJson: readString) @Default('') String image,
  }) = _Artist;

  factory Artist.fromJson(Map<String, dynamic> json) => _$ArtistFromJson(json);
}
