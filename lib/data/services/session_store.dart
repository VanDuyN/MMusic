import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logging/logging.dart';
import 'package:mmusic/data/services/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _log = Logger('session_store');

final sessionStoreProvider = Provider<SessionStore>(
  (ref) => SecureSessionStore(ref.watch(sharedPreferencesProvider)),
);

/// Keeps the login token between app starts.
abstract interface class SessionStore {
  Future<String?> readToken();
  Future<void> writeToken(String token);
  Future<void> clear();
}

/// Stores the token in the iOS Keychain or encrypted with an Android Keystore
/// key.
///
/// When the secure storage does not work on a device, nothing is written
/// anywhere else: the user stays logged in until the app closes.
class SecureSessionStore implements SessionStore {
  SecureSessionStore(this._preferences, [this._secure = _defaultStorage]);

  static const _defaultStorage = FlutterSecureStorage(
    iOptions: _appleKeychain,
    mOptions: MacOsOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  /// Never leaves the device through a backup. Readable after the first
  /// unlock, because music keeps playing while the screen is locked.
  static const _appleKeychain = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  static const _tokenKey = 'token';

  /// Set once a token left by a deleted installation is known to be gone.
  static const _initialisedKey = 'session_store_initialised';

  /// Set while whatever the secure storage holds must not be used: after a
  /// logout, and after a token could not be written over the previous one.
  /// Not a secret, so it lives in the preferences, where it also works when
  /// the secure storage does not.
  static const _loggedOutKey = 'session_store_logged_out';

  final SharedPreferences _preferences;
  final FlutterSecureStorage _secure;

  /// Ends when the operations asked for so far have ended.
  Future<void> _previous = Future.value();

  @override
  Future<String?> readToken() => _inTurn(_read);

  Future<String?> _read() async {
    if (_isSet(_loggedOutKey)) {
      await _purge();
      return null;
    }

    // Older versions kept the token in plain text in the preferences: move it.
    final legacy = _preferences.getString(_tokenKey);
    if (legacy != null) {
      await _write(legacy);
      return legacy;
    }

    // First start of a new installation. The Keychain outlives the app, so a
    // token found there belongs to a deleted installation. If it cannot be
    // deleted now, the next start tries again.
    if (!_isSet(_initialisedKey)) {
      await _purge();
      return null;
    }

    String? token;
    await _attempt(() async => token = await _secure.read(key: _tokenKey));
    return token;
  }

  @override
  Future<void> writeToken(String token) => _inTurn(() => _write(token));

  Future<void> _write(String token) async {
    // Marked first and unmarked last: if anything fails in between, the next
    // start asks for a login instead of using the previous token.
    await _attempt(() => _preferences.setBool(_loggedOutKey, true));
    final isWritten = await _attempt(
      () => _secure.write(key: _tokenKey, value: token),
    );
    await _attempt(() => _preferences.remove(_tokenKey));
    if (!isWritten) return;
    await _attempt(() => _preferences.setBool(_initialisedKey, true));
    await _attempt(() => _preferences.remove(_loggedOutKey));
  }

  @override
  Future<void> clear() => _inTurn(_clear);

  Future<void> _clear() async {
    await _attempt(() => _preferences.setBool(_loggedOutKey, true));
    await _purge();
  }

  /// One operation at a time, in the order they were asked for. Each has
  /// several steps: a logout that ran in the middle of a write would be undone
  /// by the rest of that write.
  Future<T> _inTurn<T>(Future<T> Function() action) {
    final result = _previous.then((_) => action());
    _previous = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  bool _isSet(String key) => _preferences.getBool(key) ?? false;

  Future<void> _purge() async {
    await _attempt(() => _preferences.remove(_tokenKey));
    if (await _attempt(() => _secure.delete(key: _tokenKey))) {
      await _attempt(() => _preferences.setBool(_initialisedKey, true));
    }
  }

  /// Runs [action] and returns whether it succeeded.
  static Future<bool> _attempt(Future<Object?> Function() action) async {
    try {
      // The preferences report a failed write by returning false.
      return await action() != false;
    } on Exception catch (error) {
      _log.warning('Session storage failed: ${error.runtimeType}');
      return false;
    }
  }
}
