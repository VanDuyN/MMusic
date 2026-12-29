import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Songs played on this device, most recent first.
class HistoryRepository extends ChangeNotifier {
  HistoryRepository(this._preferences);

  static const maxLength = 50;
  static const _key = 'recent_song_ids';

  final SharedPreferences _preferences;

  late List<String> _ids = List.unmodifiable(
    _preferences.getStringList(_key) ?? const <String>[],
  );
  List<String> get ids => _ids;

  void add(String songId) {
    if (_ids.firstOrNull == songId) return;
    _save([songId, ..._ids.where((id) => id != songId).take(maxLength - 1)]);
  }

  void clear() => _save(const []);

  void _save(List<String> ids) {
    _ids = List.unmodifiable(ids);
    notifyListeners();
    // Losing an entry of the history is not worth an error message.
    _preferences.setStringList(_key, ids).ignore();
  }
}
