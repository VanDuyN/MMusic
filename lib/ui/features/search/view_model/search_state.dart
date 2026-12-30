import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mmusic/data/models/album.dart';
import 'package:mmusic/data/models/artist.dart';
import 'package:mmusic/data/models/music_category.dart';
import 'package:mmusic/data/models/song.dart';

part 'search_state.freezed.dart';

/// What was found for [query]. Artists, albums and genres are there at once;
/// songs come from the server, a page at a time.
@freezed
abstract class SearchState with _$SearchState {
  const factory SearchState({
    required String query,
    @Default(<Artist>[]) List<Artist> artists,
    @Default(<Album>[]) List<Album> albums,
    @Default(<MusicCategory>[]) List<MusicCategory> categories,

    /// While a new search is under way, still the songs of the one before.
    @Default(<Song>[]) List<Song> songs,

    /// Where the next page of songs starts. Null when there is none.
    int? next,

    /// Whether songs are being asked for.
    @Default(false) bool isLoading,

    /// Why the last page of songs is missing.
    Object? error,

    /// Whether the songs come from the list on the device.
    @Default(false) bool isSaved,
  }) = _SearchState;

  const SearchState._();

  bool get isEmpty =>
      artists.isEmpty &&
      albums.isEmpty &&
      categories.isEmpty &&
      songs.isEmpty &&
      !isLoading &&
      error == null;
}
