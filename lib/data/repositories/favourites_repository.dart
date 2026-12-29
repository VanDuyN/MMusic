import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/services/api_client.dart';

/// Song ids the logged-in user has marked, newest first.
///
/// Follows [AuthRepository]: loads after login, empties after logout. Holding
/// the whole list lets every heart icon answer without its own request.
class FavouritesRepository extends ChangeNotifier {
  FavouritesRepository(this._api, this._auth) {
    _auth.addListener(_onAuthChanged);
    _onAuthChanged();
  }

  final ApiClient _api;
  final AuthRepository _auth;

  String? _email;
  List<String> _ids = const [];
  Object? _error;
  bool _isLoading = false;
  final Set<String> _pending = {};

  List<String> get ids => _ids;
  bool get isLoading => _isLoading;

  /// Why the last [load] failed; null after a success.
  Object? get error => _error;

  bool contains(String songId) => _ids.contains(songId);

  Future<void> load() async {
    final email = _email;
    if (email == null) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final body = await _api.post('getAllFavourite', {
        'email': email,
      }, idempotent: true);
      final ids = body['success'];
      if (ids is! List) throw const ApiException(ApiErrorKind.badResponse);
      if (_email != email) return;
      _ids = List.unmodifiable(ids.map((id) => '$id'));
    } on ApiException catch (error) {
      if (_email != email) return;
      _error = error;
    } finally {
      if (_email == email) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Adds or removes [songId]. The change shows at once and is taken back if
  /// the server refuses it, in which case the [ApiException] is rethrown.
  /// Repeated taps while a change is on its way are ignored.
  Future<void> toggle(String songId) async {
    final email = _email;
    if (email == null) throw StateError('Favourites need a logged-in user');
    if (!_pending.add(songId)) return;

    final adding = !contains(songId);
    _apply(songId, add: adding);
    try {
      await _api.post(adding ? 'addFavourite' : 'deleteFavourite', {
        'id': songId,
        'email': email,
      });
    } on ApiException {
      if (_email == email) _apply(songId, add: !adding);
      rethrow;
    } finally {
      _pending.remove(songId);
    }
  }

  void _apply(String songId, {required bool add}) {
    final others = _ids.where((id) => id != songId);
    _ids = List.unmodifiable(add ? [songId, ...others] : others);
    notifyListeners();
  }

  void _onAuthChanged() {
    final email = _auth.user?.email;
    if (email == _email) return;
    _email = email;
    _ids = const [];
    _error = null;
    _isLoading = false;
    _pending.clear();
    notifyListeners();
    if (email != null) unawaited(load());
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    super.dispose();
  }
}
