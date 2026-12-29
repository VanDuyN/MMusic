import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';

enum SongListKind { album, artist, category }

/// Which list: the album, artist or category with this id.
typedef SongListKey = ({SongListKind kind, String id});

/// What stands above the songs.
typedef SongListHeader = ({String name, String description, String image});

final songListViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<SongListViewModel, List<Song>, SongListKey>(SongListViewModel.new);

/// The songs of one album, artist or category.
class SongListViewModel extends AsyncNotifier<List<Song>> {
  SongListViewModel(this._key);

  final SongListKey _key;

  @override
  Future<List<Song>> build() {
    final catalog = ref.watch(catalogRepositoryProvider);
    return switch (_key.kind) {
      SongListKind.album => _songsOfAlbum(catalog),
      SongListKind.artist => catalog.songsByArtist(_key.id),
      SongListKind.category => catalog.songsByCategory(_key.id),
    };
  }

  Future<List<Song>> _songsOfAlbum(CatalogRepository catalog) async {
    final albums = await catalog.albums();
    final album = albums.where((album) => album.id == _key.id).firstOrNull;
    if (album == null) throw const ApiException(ApiErrorKind.notFound);
    return catalog.songsByIds(album.songIds);
  }

  /// Asks the server again; throws when that fails and keeps the old songs.
  Future<void> refresh() async {
    // An album's songs and the header come from the catalogue.
    await ref.read(catalogueViewModelProvider.notifier).refresh();
    if (!ref.mounted) return; // The screen was closed in the meantime.
    ref.invalidateSelf();
    await future;
  }
}

/// Null while the catalogue is loading, or when it has no such entry.
final songListHeaderProvider = Provider.autoDispose
    .family<SongListHeader?, SongListKey>((ref, key) {
      final catalogue = ref.watch(catalogueViewModelProvider).value;
      if (catalogue == null) return null;
      return switch (key.kind) {
        SongListKind.album => [
          for (final album in catalogue.albums)
            if (album.id == key.id)
              (name: album.name, description: album.title, image: album.image),
        ],
        SongListKind.artist => [
          for (final artist in catalogue.artists)
            if (artist.id == key.id)
              (
                name: artist.name,
                description: artist.title,
                image: artist.image,
              ),
        ],
        SongListKind.category => [
          for (final category in catalogue.categories)
            if (category.id == key.id)
              (
                name: category.name,
                description: category.title,
                image: category.image,
              ),
        ],
      }.firstOrNull;
    });
