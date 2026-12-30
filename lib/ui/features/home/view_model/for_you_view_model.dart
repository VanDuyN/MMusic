import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/data/repositories/suggestions_repository.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';

const _length = 20;

/// The songs under "for you": what the server suggests to who is logged in, and
/// otherwise the first songs of the catalogue.
///
/// Asks again whenever the catalogue is loaded again, but not after each song:
/// the row must not change under the user's finger.
final forYouProvider = FutureProvider<List<Song>>((ref) async {
  final email = ref.watch(
    sessionViewModelProvider.select((session) => session.user?.email),
  );
  // Whoever clears the history does not want to be reminded of it.
  ref.listen(historyRepositoryProvider, (before, now) {
    if (now.isEmpty && (before?.isNotEmpty ?? false)) ref.invalidateSelf();
  });
  final catalogue = await ref.watch(catalogueViewModelProvider.future);
  final usual = catalogue.songs.take(_length).toList();
  if (!ref.mounted || email == null || ref.read(catalogueIsSavedProvider)) {
    return usual;
  }
  try {
    await ref.read(historyRepositoryProvider.notifier).sync();
    if (!ref.mounted) return usual;
    final ids = await ref
        .read(suggestionsRepositoryProvider)
        .songIds(email: email, limit: _length);
    final byId = {for (final song in catalogue.songs) song.id: song};
    final suggested = [for (final id in ids) ?byId[id]];
    return suggested.isEmpty ? usual : suggested;
  } on ApiException {
    // Suggestions are an extra; their absence is not worth an error message.
    return usual;
  }
});
