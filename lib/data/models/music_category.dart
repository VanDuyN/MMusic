import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mmusic/data/models/json_read.dart';

part 'music_category.freezed.dart';
part 'music_category.g.dart';

@freezed
abstract class MusicCategory with _$MusicCategory {
  const factory MusicCategory({
    @JsonKey(name: '_id', fromJson: readId) required String id,
    @JsonKey(fromJson: readString) required String name,
    @JsonKey(fromJson: readString) @Default('') String title,
    @JsonKey(fromJson: readString) @Default('') String image,
  }) = _MusicCategory;

  factory MusicCategory.fromJson(Map<String, dynamic> json) =>
      _$MusicCategoryFromJson(json);
}
