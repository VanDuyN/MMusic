import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';

final catalogueViewModelProvider =
    AsyncNotifierProvider<CatalogueViewModel, Catalogue>(
      CatalogueViewModel.new,
    );

/// The whole catalogue, shared by every screen that shows a part of it.
class CatalogueViewModel extends AsyncNotifier<Catalogue> {
  late DateTime _askedAt;
  bool _isCatchingUp = false;

  @override
  Future<Catalogue> build() {
    _askedAt = DateTime.now();
    return ref.watch(catalogRepositoryProvider).all();
  }

  /// For when the user comes back to the app: asks again if nothing was loaded,
  /// if this is the saved copy, or if it is older than [maxAge]. Nobody asked
  /// for it, so a failure goes unmentioned.
  Future<void> catchUp({Duration maxAge = const Duration(hours: 1)}) async {
    if (state.isLoading || _isCatchingUp) return;
    final isCurrent =
        state.hasValue && !ref.read(catalogRepositoryProvider).usesSavedCopy;
    if (isCurrent && DateTime.now().difference(_askedAt) < maxAge) return;
    _isCatchingUp = true;
    try {
      await refresh();
    } on ApiException {
      // What was on the screen stays there.
    } finally {
      _isCatchingUp = false;
    }
  }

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
