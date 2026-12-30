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

  /// For each song that was put back: the whole list from before it was
  /// removed. The server does not know the place and has it as the newest, so
  /// this lasts only as long as the app runs.
  final Map<String, List<String>> _places = {};
  int _loads = 0;

  ApiClient get _api => ref.read(apiClientProvider);

  @override
  Favourites build() {
    // Only another account starts this over, not a refreshed profile.
    _email = ref.watch(authRepositoryProvider.select((s) => s.user?.email));
    _pending.clear();
    _changes.clear();
    _places.clear();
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
      _places.forEach((id, place) {
        if (state.contains(id)) _apply(id, add: true, place: place);
      });
      _changes.forEach(
        (id, added) => _apply(id, add: added, place: _places[id]),
      );
    } on ApiException catch (error) {
      if (isOutdated()) return;
      state = state.copyWith(isLoading: false, error: error);
    }
  }

  /// Adds or removes [songId]. The change shows at once and is taken back if
  /// the server refuses it, in which case the [ApiException] is rethrown.
  /// Repeated taps while a change is on its way are ignored.
  Future<void> toggle(String songId) => _toggle(songId);

  /// Adds [songId] again, where it was in [place]: the list from before it was
  /// removed.
  Future<void> putBack(String songId, {required List<String> place}) async {
    if (state.contains(songId)) return;
    await _toggle(songId, place: place);
  }

  Future<void> _toggle(String songId, {List<String>? place}) async {
    final email = _email;
    if (email == null) throw StateError('Favourites need a logged-in user');
    if (!_pending.add(songId)) return;

    final adding = !state.contains(songId);
    final before = state.ids;
    final oldPlace = _places.remove(songId);
    if (place != null) _places[songId] = place;
    _apply(songId, add: adding, place: place);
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
        _places.remove(songId);
        if (oldPlace != null) _places[songId] = oldPlace;
        _apply(songId, add: !adding, place: before);
      }
      rethrow;
    } finally {
      _pending.remove(songId);
    }
  }

  /// The answer belongs to an account that is no longer logged in.
  bool _isStale(String email) => !ref.mounted || _email != email;

  /// A song that is added comes first, or where it was in [place].
  void _apply(String songId, {required bool add, List<String>? place}) {
    final ids = state.ids.where((id) => id != songId).toList();
    if (add) {
      ids.insert(place == null ? 0 : _indexIn(ids, songId, place), songId);
    }
    state = state.copyWith(ids: ids);
  }

  /// Next to the nearest song that is still there, as others may have come or
  /// gone since.
  static int _indexIn(List<String> ids, String songId, List<String> place) {
    final index = place.indexOf(songId);
    if (index < 0) return 0;
    for (final previous in place.take(index).toList().reversed) {
      final at = ids.indexOf(previous);
      if (at >= 0) return at + 1;
    }
    for (final next in place.skip(index + 1)) {
      final at = ids.indexOf(next);
      if (at >= 0) return at;
    }
    return 0;
  }
}
