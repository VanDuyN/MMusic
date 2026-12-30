import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/album.dart';
import 'package:mmusic/data/models/artist.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/data/models/music_category.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/search/name_index.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/features/search/view_model/search_state.dart';

final searchViewModelProvider =
    NotifierProvider.autoDispose<SearchViewModel, SearchState?>(
      SearchViewModel.new,
    );

typedef _Names = ({
  NameIndex<Artist> artists,
  NameIndex<Album> albums,
  NameIndex<MusicCategory> categories,
});

/// What matches the search. Null while nothing is typed.
class SearchViewModel extends Notifier<SearchState?> {
  /// How long the typing has to rest before the server is asked.
  static const typingPause = Duration(milliseconds: 300);

  _Names? _names;
  Timer? _typing;

  /// Counts the searches, so that a late answer to an earlier one is dropped.
  int _search = 0;

  @override
  SearchState? build() {
    _names = _index(ref.read(catalogueViewModelProvider).value);
    ref
      ..listen(catalogueViewModelProvider, (_, next) {
        _names = _index(next.value) ?? _names;
        if (state case final now?) state = _withNames(now);
      })
      ..onDispose(() => _typing?.cancel());
    return null;
  }

  void search(String text) {
    final query = text.trim();
    final before = state;
    if (query == (before?.query ?? '')) return;
    _typing?.cancel();
    final search = ++_search;
    if (query.isEmpty) {
      state = null;
      return;
    }
    state = _withNames(
      SearchState(
        query: query,
        songs: before?.songs ?? const [],
        isSaved: before?.isSaved ?? false,
        isLoading: true,
      ),
    );
    _typing = Timer(typingPause, () => unawaited(_load(search)));
  }

  /// Asks for the next page of songs, unless there is none or it is on its way.
  Future<void> loadMore() async {
    final now = state;
    if (now == null || now.isLoading || now.error != null) return;
    if (now.next case final from?) {
      state = now.copyWith(isLoading: true);
      await _load(_search, from: from);
    }
  }

  /// Asks again for the page that failed, or for all of it after a search on
  /// the device.
  Future<void> retry() async {
    final now = state;
    if (now == null || now.isLoading) return;
    state = now.copyWith(isLoading: true, error: null);
    await _load(_search, from: now.next ?? 0);
  }

  Future<void> _load(int search, {int from = 0}) async {
    try {
      final page = await ref
          .read(catalogRepositoryProvider)
          .searchSongs(state!.query, from: from);
      if (!ref.mounted || search != _search) return;
      final earlier = from == 0 ? const <Song>[] : state!.songs;
      // A song that was added or hidden in between moves the pages.
      final known = {for (final song in earlier) song.id};
      state = state!.copyWith(
        songs: [
          ...earlier,
          for (final song in page.songs)
            if (known.add(song.id)) song,
        ],
        next: page.next,
        isSaved: page.isSaved,
        isLoading: false,
      );
    } on ApiException catch (error) {
      if (!ref.mounted || search != _search) return;
      state = state!.copyWith(
        // The songs of the search before do not belong to this one.
        songs: from == 0 ? const [] : state!.songs,
        isSaved: false,
        isLoading: false,
        error: error,
      );
    }
  }

  static _Names? _index(Catalogue? catalogue) => catalogue == null
      ? null
      : (
          artists: NameIndex(catalogue.artists, (it) => it.name),
          albums: NameIndex(
            catalogue.albums,
            (it) => '${it.name} ${it.artistName}',
          ),
          categories: NameIndex(catalogue.categories, (it) => it.name),
        );

  SearchState _withNames(SearchState now) {
    final names = _names;
    if (names == null) return now;
    return now.copyWith(
      artists: names.artists.find(now.query),
      albums: names.albums.find(now.query),
      categories: names.categories.find(now.query),
    );
  }
}
