import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/services/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What was playing: the songs, which of them, and how far it was.
typedef LastQueue = ({List<String> songIds, int index, Duration position});

final lastQueueRepositoryProvider = Provider<LastQueueRepository>(
  (ref) => LastQueueRepository(ref.watch(sharedPreferencesProvider)),
);

/// Keeps the queue on this device, so that the app can continue where it was.
class LastQueueRepository {
  const LastQueueRepository(this._preferences);

  /// As many as the server looks up in one request.
  static const maxLength = 500;
  static const _key = 'last_queue';

  final SharedPreferences _preferences;

  /// Null when there is nothing to continue, or nothing readable.
  LastQueue? read() {
    try {
      if (jsonDecode(_preferences.getString(_key) ?? '')
          case {
            'ids': final List<dynamic> ids,
            'index': final int index,
            'position': final int position,
          }
          when index >= 0 && index < ids.length && position >= 0) {
        return (
          songIds: ids.cast<String>().toList(),
          index: index,
          position: Duration(milliseconds: position),
        );
      }
    } on FormatException {
      // Nothing saved yet, or damaged.
    } on TypeError {
      // Not what this version writes.
    }
    return null;
  }

  /// Of a longer queue it keeps the current song and what comes after it.
  void save(LastQueue queue) {
    final (:songIds, :index, :position) = queue;
    final tooMany = songIds.length - maxLength;
    final from = tooMany <= 0 ? 0 : index.clamp(0, tooMany);
    _preferences
        .setString(
          _key,
          jsonEncode({
            'ids': songIds.skip(from).take(maxLength).toList(),
            'index': index - from,
            'position': position.inMilliseconds,
          }),
        )
        .ignore();
  }

  void clear() => _preferences.remove(_key).ignore();
}
