import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';

/// The marked songs, newest first; null when nobody is logged in.
///
/// Combines the marked ids with the catalogue, so removing a heart takes the
/// song out at once.
final favouriteSongsProvider = Provider.autoDispose<AsyncValue<List<Song>>?>((
  ref,
) {
  final isLoggedIn = ref.watch(
    authRepositoryProvider.select((session) => session.isLoggedIn),
  );
  if (!isLoggedIn) return null;

  final favourites = ref.watch(favouritesRepositoryProvider);
  if (favourites.ids.isEmpty) {
    if (favourites.isLoading) return const AsyncLoading();
    final error = favourites.error;
    return error == null
        ? const AsyncData([])
        : AsyncError(error, StackTrace.empty);
  }
  return ref.watch(catalogueViewModelProvider).whenData((catalogue) {
    final byId = {for (final song in catalogue.songs) song.id: song};
    return [for (final id in favourites.ids) ?byId[id]];
  });
});

/// Asks for whatever is missing again: the marked ids, the catalogue, or both.
final reloadFavouriteSongsProvider = Provider<Future<void> Function()>(
  (ref) => () {
    if (ref.read(catalogueViewModelProvider).hasError) {
      ref.invalidate(catalogueViewModelProvider);
    }
    return ref.read(favouritesRepositoryProvider.notifier).load();
  },
);
