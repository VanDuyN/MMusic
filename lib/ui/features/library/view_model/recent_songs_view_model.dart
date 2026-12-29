import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';

/// Songs played on this device, most recent first. Songs the catalogue no
/// longer has are left out.
final recentSongsProvider = Provider.autoDispose<AsyncValue<List<Song>>>((ref) {
  final ids = ref.watch(historyRepositoryProvider);
  return ref.watch(catalogueViewModelProvider).whenData((catalogue) {
    final byId = {for (final song in catalogue.songs) song.id: song};
    return [for (final id in ids) ?byId[id]];
  });
});
