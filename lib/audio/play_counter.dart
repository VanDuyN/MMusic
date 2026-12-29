import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';

final _log = Logger('play counter');

final playCounterProvider = Provider<PlayCounter>((ref) {
  final counter = PlayCounter(
    handler: ref.watch(songHandlerProvider),
    catalog: ref.watch(catalogRepositoryProvider),
  );
  ref.onDispose(counter.dispose);
  return counter;
});

/// Tells the server which songs are really listened to, for the most played
/// albums. Skipping through songs, or dragging the slider, does not count.
class PlayCounter {
  PlayCounter({required this._handler, required this._catalog});

  /// What has to be heard of a song, or half of it when it is shorter.
  static const listenedAfter = Duration(seconds: 30);

  /// The player reports its position several times a second. A larger step is
  /// the user moving to another place.
  static const _largestStep = Duration(seconds: 2);

  final SongHandler _handler;
  final CatalogRepository _catalog;

  StreamSubscription<void>? _subscription;
  String? _songId;
  Duration _position = Duration.zero;
  Duration _heard = Duration.zero;
  bool _isCounted = false;

  void start() => _subscription ??= _handler.positionStream.listen(_follow);

  void _follow(Duration position) {
    final song = _handler.mediaItem.value;
    final step = position - _position;
    // Back at the beginning: played again, by the repeat button for example.
    final restarted = step.isNegative && position < _largestStep;
    _position = position;
    if (song?.id != _songId || restarted) {
      _songId = song?.id;
      _heard = Duration.zero;
      _isCounted = false;
      return;
    }
    if (song == null || _isCounted) return;
    if (step.isNegative || step > _largestStep) return;
    _heard += step;

    final half = (song.duration ?? listenedAfter * 2) ~/ 2;
    final enough = half < listenedAfter ? half : listenedAfter;
    if (_heard == Duration.zero || _heard < enough) return;
    _isCounted = true;
    unawaited(_report(song.id));
  }

  Future<void> _report(String songId) async {
    try {
      await _catalog.countPlay(songId);
    } on ApiException catch (error) {
      // Nothing the listener has to know about.
      _log.info('A play was not counted', error);
    }
  }

  void dispose() => _subscription?.cancel();
}
