import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:mmusic/data/models/listening_history.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/services/api_client.dart';
import 'package:mmusic/data/services/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _log = Logger('history');

final historyRepositoryProvider =
    NotifierProvider<HistoryRepository, List<String>>(HistoryRepository.new);

/// Ids of the songs played, most recent first.
///
/// Always kept on this device, one history for each account and one for when
/// nobody is logged in. That of an account is also brought in line with the
/// server, and so with the other devices. Without a connection it goes on here
/// and catches up later: every [sync] sends the whole history, so there is
/// nothing to remember about what the server missed.
class HistoryRepository extends Notifier<List<String>> {
  static const maxLength = ListeningHistory.maxLength;
  static const _guestKey = 'history';

  /// Ids without times, from versions before the history was synchronised.
  static const _oldKey = 'recent_song_ids';

  String? _email;
  ListeningHistory _history = ListeningHistory.empty;
  Future<void>? _syncing;
  bool _hasNews = false;

  SharedPreferences get _preferences => ref.read(sharedPreferencesProvider);

  @override
  List<String> build() {
    ref.watch(sharedPreferencesProvider);
    // Only another account starts this over, not a refreshed profile.
    final email = ref.watch(
      authRepositoryProvider.select((s) => s.user?.email),
    );
    _email = email;
    _takeOverOldHistory();
    _history = _read(_keyOf(email));
    if (email != null) {
      _adoptGuestHistory(email);
      // The state cannot be changed while it is being built.
      scheduleMicrotask(() {
        if (ref.mounted) unawaited(sync());
      });
    }
    return List.unmodifiable(_history.songIds);
  }

  /// Called again and again while a song plays, so the song in front is not
  /// news.
  void add(String songId) {
    if (state.firstOrNull == songId) return;
    _keep(_history.played(songId, now: _now()));
    unawaited(sync());
  }

  /// On every device of the account, once each has been online.
  void clear() {
    _keep(_history.cleared(now: _now()));
    unawaited(sync());
  }

  /// Exchanges the history with the server when somebody is logged in. Never
  /// throws: what could not be sent now goes along the next time.
  Future<void> sync() {
    if (_email == null) return Future.value();
    _hasNews = true;
    return _syncing ??= _sync();
  }

  /// Removes what this device keeps for an account that was deleted.
  void forget(String email) => _preferences.remove(_keyOf(email)).ignore();

  Future<void> _sync() async {
    try {
      while (_hasNews) {
        _hasNews = false;
        final email = _email;
        if (email == null) return;
        final sent = _history;
        try {
          final body = await ref.read(apiClientProvider).post('syncHistory', {
            'email': email,
            ...sent.toJson(),
          }, idempotent: true);
          final answer = ListeningHistory.fromJson(body['success']);
          if (!ref.mounted) return;
          if (_isStale(email)) continue;
          _keep(_history.afterSync(sent: sent, answer: answer));
        } on Exception catch (error) {
          _log.info('History not synchronised', error);
          // For another account it is worth trying.
          if (!ref.mounted || !_isStale(email)) return;
        }
      }
    } finally {
      _syncing = null;
    }
  }

  /// The answer belongs to an account that is no longer logged in. Asks the
  /// session itself: this notifier starts over only when somebody looks at it.
  bool _isStale(String email) =>
      _email != email || ref.read(authRepositoryProvider).user?.email != email;

  void _keep(ListeningHistory history) {
    _history = history;
    _write(_keyOf(_email), history);
    final ids = history.songIds;
    if (!listEquals(ids, state)) state = List.unmodifiable(ids);
  }

  /// What was played before logging in belongs to whoever logs in.
  void _adoptGuestHistory(String email) {
    final guest = _read(_guestKey);
    if (guest.entries.isEmpty) return;
    _history = _history.withEntries(guest.entries);
    _write(_keyOf(email), _history);
    _write(_guestKey, ListeningHistory.empty);
  }

  /// The times are not known, only the order. They count as long ago.
  void _takeOverOldHistory() {
    final ids = _preferences.getStringList(_oldKey);
    if (ids == null) return;
    _write(
      _guestKey,
      _read(_guestKey).withEntries([
        for (final (index, id) in ids.take(maxLength).indexed)
          (id: id, playedAt: maxLength - index),
      ]),
    );
    _preferences.remove(_oldKey).ignore();
  }

  ListeningHistory _read(String key) {
    try {
      final saved = _preferences.getString(key);
      if (saved != null) return ListeningHistory.fromJson(jsonDecode(saved));
    } on FormatException catch (error) {
      _log.warning('Saved history not readable', error);
    }
    return ListeningHistory.empty;
  }

  /// Losing an entry of the history is not worth an error message.
  void _write(String key, ListeningHistory history) =>
      _preferences.setString(key, jsonEncode(history.toJson())).ignore();

  static String _keyOf(String? email) =>
      email == null ? _guestKey : '$_guestKey:$email';

  static int _now() => DateTime.now().millisecondsSinceEpoch;
}
