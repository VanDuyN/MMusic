import 'package:flutter/foundation.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/user_profile.dart';
import 'package:mmusic/data/services/api_client.dart';
import 'package:mmusic/data/services/session_store.dart';

/// Who is logged in. Notifies when that, or the loaded profile, changes.
class AuthRepository extends ChangeNotifier {
  AuthRepository(this._api, this._store) {
    _api.onTokenRejected = _endRejectedSession;
  }

  final ApiClient _api;
  final SessionStore _store;

  UserProfile? _user;
  bool _sessionExpired = false;

  /// Null when logged out. Right after a start the profile may hold only the
  /// email address, until the server has answered.
  UserProfile? get user => _user;
  bool get isLoggedIn => _user != null;

  /// True once after the server or the clock ended a session the user did not
  /// end. Reading it resets it, so the notice is shown a single time.
  bool takeSessionExpired() {
    final value = _sessionExpired;
    _sessionExpired = false;
    return value;
  }

  /// Picks up the stored session. Never throws: a missing, damaged or expired
  /// token means logged out, and an unreachable server keeps the session.
  Future<void> restore() async {
    final token = await _store.readToken();
    if (token == null) return;
    final email = _emailIn(token);
    if (email == null) {
      _sessionExpired = true;
      await _store.clear();
      notifyListeners();
      return;
    }
    _start(token, email);
    await refreshProfile();
  }

  /// With [remember] false the session ends when the app closes.
  Future<void> login({
    required String email,
    required String password,
    bool remember = true,
  }) async {
    final body = await _api.post('login', {
      'email': email.trim(),
      'password': password,
    });
    final token = body['token'];
    final tokenEmail = token is String ? _emailIn(token) : null;
    if (token is! String || tokenEmail == null) {
      throw const ApiException(ApiErrorKind.badResponse);
    }
    remember ? await _store.writeToken(token) : await _store.clear();
    _start(token, tokenEmail);
    await refreshProfile();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) => _api.post('register', {
    'name': name.trim(),
    'email': email.trim(),
    'password': password,
  });

  /// Loads name and picture. Failure is not fatal: the email from the token is
  /// enough to stay logged in.
  Future<void> refreshProfile() async {
    final email = _user?.email;
    if (email == null) return;
    try {
      final body = await _api.post('getDataUser', {
        'email': email,
      }, idempotent: true);
      final data = body['data'];
      if (data is! Map<String, dynamic> || _user?.email != email) return;
      _user = UserProfile.fromJson(data);
      notifyListeners();
    } on ApiException catch (error) {
      debugPrint('Profile not loaded: $error');
    }
  }

  Future<void> logout() async {
    _api.token = null;
    _user = null;
    notifyListeners();
    await _store.clear();
  }

  void _start(String token, String email) {
    _api.token = token;
    _user = UserProfile(email: email);
    _sessionExpired = false;
    notifyListeners();
  }

  void _endRejectedSession() {
    _sessionExpired = true;
    logout();
  }

  /// The email in a valid, unexpired token; null for anything else.
  static String? _emailIn(String token) {
    final claims = JwtDecoder.tryDecode(token);
    final email = claims?['email'];
    if (claims == null || email is! String || email.isEmpty) return null;
    final expiry = claims['exp'];
    if (expiry is num) {
      final expiresAt = DateTime.fromMillisecondsSinceEpoch(
        (expiry * 1000).round(),
      );
      if (!expiresAt.isAfter(DateTime.now())) return null;
    }
    return email;
  }
}
