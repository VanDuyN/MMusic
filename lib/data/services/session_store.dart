import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the login token between app starts.
class SessionStore {
  SessionStore(this._preferences);

  static const _tokenKey = 'token';

  final SharedPreferences _preferences;

  String? readToken() => _preferences.getString(_tokenKey);

  Future<void> writeToken(String token) =>
      _preferences.setString(_tokenKey, token);

  Future<void> clear() => _preferences.remove(_tokenKey);
}
