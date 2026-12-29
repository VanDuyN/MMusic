import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';

final catalogueViewModelProvider =
    AsyncNotifierProvider<CatalogueViewModel, Catalogue>(
      CatalogueViewModel.new,
    );

/// The whole catalogue, shared by every screen that shows a part of it.
class CatalogueViewModel extends AsyncNotifier<Catalogue> {
  @override
  Future<Catalogue> build() => ref.watch(catalogRepositoryProvider).all();

  /// Asks the server again. What was loaded before stays when it fails, and the
  /// error is thrown so the screen can mention it.
  Future<void> refresh() async {
    await ref.read(catalogRepositoryProvider).refresh();
    if (!ref.mounted) return; // The screen was closed in the meantime.
    ref.invalidateSelf();
    await future;
  }

  /// Asks again when one of these songs is not in the catalogue on screen: it
  /// was added on the server since.
  Future<void> refreshIfMissing(Iterable<String> songIds) async {
    final songs = state.value?.songs;
    if (songs == null) return;
    final known = {for (final song in songs) song.id};
    if (!songIds.every(known.contains)) await refresh();
  }
}

/// Whether the catalogue on screen is the copy saved on the device, because
/// the server could not be reached.
final catalogueIsSavedProvider = Provider<bool>((ref) {
  final catalogue = ref.watch(catalogueViewModelProvider);
  return catalogue.hasValue &&
      ref.watch(catalogRepositoryProvider).usesSavedCopy;
});
