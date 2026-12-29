import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/favourites.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/services/api_client.dart';

final favouritesRepositoryProvider =
    NotifierProvider<FavouritesRepository, Favourites>(
      FavouritesRepository.new,
    );

/// Songs the logged-in user has marked.
///
/// Follows the session: loads after login, empties after logout. Holding the
/// whole list lets every heart icon answer without its own request.
class FavouritesRepository extends Notifier<Favourites> {
  String? _email;
  final Set<String> _pending = {};

  /// What was added (true) or removed since the current load was asked for: its
  /// answer may have been written before these.
  final Map<String, bool> _changes = {};
  int _loads = 0;

  ApiClient get _api => ref.read(apiClientProvider);

  @override
  Favourites build() {
    // Only another account starts this over, not a refreshed profile.
    _email = ref.watch(authRepositoryProvider.select((s) => s.user?.email));
    _pending.clear();
    _changes.clear();
    if (_email == null) return const Favourites();
    // The state cannot be changed while it is being built.
    scheduleMicrotask(() {
      if (ref.mounted) unawaited(load());
    });
    return const Favourites(isLoading: true);
  }

  Future<void> load() async {
    final email = _email;
    if (email == null) return;
    final load = ++_loads;
    // Only the newest answer counts, should two be on their way.
    bool isOutdated() => _isStale(email) || load != _loads;
    state = state.copyWith(isLoading: true, error: null);
    _changes.removeWhere((id, _) => !_pending.contains(id));
    try {
      final body = await _api.post('getAllFavourite', {
        'email': email,
      }, idempotent: true);
      final ids = body['success'];
      if (ids is! List) throw const ApiException(ApiErrorKind.badResponse);
      if (isOutdated()) return;
      state = Favourites(ids: [for (final id in ids) '$id'], isLoaded: true);
      _changes.forEach((id, added) => _apply(id, add: added));
    } on ApiException catch (error) {
      if (isOutdated()) return;
      state = state.copyWith(isLoading: false, error: error);
    }
  }

  /// Adds or removes [songId]. The change shows at once and is taken back if
  /// the server refuses it, in which case the [ApiException] is rethrown.
  /// Repeated taps while a change is on its way are ignored.
  Future<void> toggle(String songId) async {
    final email = _email;
    if (email == null) throw StateError('Favourites need a logged-in user');
    if (!_pending.add(songId)) return;

    final adding = !state.contains(songId);
    _apply(songId, add: adding);
    _changes[songId] = adding;
    try {
      await _api.post(adding ? 'addFavourite' : 'deleteFavourite', {
        'id': songId,
        'email': email,
      });
      // The server answers again, so what could not be loaded can be now.
      if (!_isStale(email) && state.error != null) unawaited(load());
    } on ApiException {
      if (!_isStale(email)) {
        _changes.remove(songId);
        _apply(songId, add: !adding);
      }
      rethrow;
    } finally {
      _pending.remove(songId);
    }
  }

  /// The answer belongs to an account that is no longer logged in.
  bool _isStale(String email) => !ref.mounted || _email != email;

  void _apply(String songId, {required bool add}) {
    final others = state.ids.where((id) => id != songId);
    state = state.copyWith(ids: add ? [songId, ...others] : others.toList());
  }
}
