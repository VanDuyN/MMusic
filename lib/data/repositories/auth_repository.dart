import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:logging/logging.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/session.dart';
import 'package:mmusic/data/models/user_profile.dart';
import 'package:mmusic/data/services/api_client.dart';
import 'package:mmusic/data/services/session_store.dart';

final _log = Logger('auth');

final authRepositoryProvider = NotifierProvider<AuthRepository, Session>(
  AuthRepository.new,
);

/// Starts, keeps and ends the session. The state is who is logged in.
class AuthRepository extends Notifier<Session> {
  ApiClient get _api => ref.read(apiClientProvider);
  SessionStore get _store => ref.read(sessionStoreProvider);

  @override
  Session build() {
    _api.onTokenRejected = _endRejectedSession;
    return const Session();
  }

  /// Call once the user has been told that the session ended.
  void acknowledgeExpiry() => state = state.copyWith(expired: false);

  /// Picks up the stored session. Never throws: a missing, damaged or expired
  /// token means logged out, and an unreachable server keeps the session.
  Future<void> restore() async {
    final token = await _store.readToken();
    // The user may have been quicker with the login form.
    if (token == null || state.isLoggedIn) return;
    final email = _emailIn(token);
    if (email == null) {
      state = const Session(expired: true);
      await _store.clear();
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
    final email = state.user?.email;
    if (email == null) return;
    try {
      final body = await _api.post('getDataUser', {
        'email': email,
      }, idempotent: true);
      final data = body['data'];
      if (!ref.mounted || data is! Map<String, dynamic>) return;
      if (state.user?.email != email) return;
      state = Session(user: UserProfile.fromJson(data));
    } on ApiException catch (error) {
      _log.warning('Profile not loaded', error);
    }
  }

  Future<void> logout() => _end(const Session());

  void _start(String token, String email) {
    _api.token = token;
    state = Session(user: UserProfile(email: email));
  }

  void _endRejectedSession() => unawaited(_end(const Session(expired: true)));

  Future<void> _end(Session ended) async {
    _api.token = null;
    state = ended;
    await _store.clear();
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
