import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/services/preferences.dart';

final historyRepositoryProvider =
    NotifierProvider<HistoryRepository, List<String>>(HistoryRepository.new);

/// Ids of the songs played on this device, most recent first.
class HistoryRepository extends Notifier<List<String>> {
  static const maxLength = 50;
  static const _key = 'recent_song_ids';

  @override
  List<String> build() => List.unmodifiable(
    ref.watch(sharedPreferencesProvider).getStringList(_key) ??
        const <String>[],
  );

  void add(String songId) {
    if (state.firstOrNull == songId) return;
    _save([songId, ...state.where((id) => id != songId).take(maxLength - 1)]);
  }

  void clear() => _save(const []);

  void _save(List<String> ids) {
    state = List.unmodifiable(ids);
    // Losing an entry of the history is not worth an error message.
    ref.read(sharedPreferencesProvider).setStringList(_key, ids).ignore();
  }
}
