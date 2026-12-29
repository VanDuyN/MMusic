import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  static const _initialisedKey = 'session_store_initialised';

  final SharedPreferences _preferences;
  final FlutterSecureStorage _secure;

  @override
  Future<String?> readToken() async {
    if (_preferences.getBool(_initialisedKey) ?? false) {
      return _guard(() => _secure.read(key: _tokenKey));
    }

    // First run of this version. Older versions kept the token in plain text
    // in the preferences: move it. Without one this is a new installation, and
    // a token found in the Keychain is left over from a deleted one.
    final legacy = _preferences.getString(_tokenKey);
    if (legacy == null) {
      await _guard(() => _secure.delete(key: _tokenKey));
    } else {
      await _guard(() => _secure.write(key: _tokenKey, value: legacy));
      await _preferences.remove(_tokenKey);
    }
    await _preferences.setBool(_initialisedKey, true);
    return legacy;
  }

  @override
  Future<void> writeToken(String token) =>
      _guard(() => _secure.write(key: _tokenKey, value: token));

  @override
  Future<void> clear() => _guard(() => _secure.delete(key: _tokenKey));

  static Future<T?> _guard<T>(Future<T?> Function() action) async {
    try {
      return await action();
    } on PlatformException catch (error) {
      debugPrint('Secure storage is unavailable: ${error.code}');
      return null;
    }
  }
}
