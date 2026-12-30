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
  if (!favourites.isLoaded) {
    final error = favourites.error;
    return error == null
        ? const AsyncLoading()
        : AsyncError(error, StackTrace.empty);
  }
  if (favourites.ids.isEmpty) return const AsyncData([]);
  return ref.watch(catalogueViewModelProvider).whenData((catalogue) {
    final byId = {for (final song in catalogue.songs) song.id: song};
    return [for (final id in favourites.ids) ?byId[id]];
  });
});

/// Prepares marking a song again, in its old place, after it was removed: to be
/// asked for while it is still there. What it returns can also be called once
/// the screen is gone, and does nothing for another account.
final undoFavouriteRemovalProvider =
    Provider<Future<void> Function() Function(String songId)>(
      (ref) => (songId) {
        String? email() => ref.read(authRepositoryProvider).user?.email;
        final before = email();
        final place = ref.read(favouritesRepositoryProvider).ids;
        return () async {
          if (before == null || email() != before) return;
          await ref
              .read(favouritesRepositoryProvider.notifier)
              .putBack(songId, place: place);
        };
      },
    );

/// Asks for whatever is missing again: the marked ids, the catalogue, or both.
final reloadFavouriteSongsProvider = Provider<Future<void> Function()>(
  (ref) => () async {
    if (ref.read(catalogueViewModelProvider).hasError) {
      ref.invalidate(catalogueViewModelProvider);
    }
    await ref.read(favouritesRepositoryProvider.notifier).load();
    await ref
        .read(catalogueViewModelProvider.notifier)
        .refreshIfMissing(ref.read(favouritesRepositoryProvider).ids);
  },
);
