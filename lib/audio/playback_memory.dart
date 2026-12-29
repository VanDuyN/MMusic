import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/data/repositories/last_queue_repository.dart';

final _log = Logger('playback memory');

final playbackMemoryProvider = Provider<PlaybackMemory>((ref) {
  final memory = PlaybackMemory(
    handler: ref.watch(songHandlerProvider),
    catalog: ref.watch(catalogRepositoryProvider),
    lastQueue: ref.watch(lastQueueRepositoryProvider),
    onPlayed: (songId) =>
        ref.read(historyRepositoryProvider.notifier).add(songId),
  );
  ref.onDispose(memory.dispose);
  return memory;
});

/// Remembers on this device what is played: the listening history, and the
/// queue, to continue with after a restart.
class PlaybackMemory {
  PlaybackMemory({
    required this._handler,
    required this._catalog,
    required this._lastQueue,
    required this._onPlayed,
  });

  /// How much of a song is heard again at most when the system ends the app.
  static const saveEvery = Duration(seconds: 10);

  final SongHandler _handler;
  final CatalogRepository _catalog;
  final LastQueueRepository _lastQueue;
  final void Function(String songId) _onPlayed;

  final _subscriptions = <StreamSubscription<void>>[];
  bool _isDisposed = false;
  Duration _savedPosition = Duration.zero;

  /// Puts the last queue back, paused, and keeps track from then on.
  Future<void> start() async {
    _subscriptions.add(
      _handler.playbackState.listen((state) {
        final song = _handler.mediaItem.value;
        if (state.playing && song != null) _onPlayed(song.id);
      }),
    );
    await _restore();
    if (_isDisposed) return;
    // Only now: a queue that is still being put back must not be saved.
    _subscriptions.addAll([
      _handler.queue.listen((_) => _save()),
      _handler.mediaItem.map((song) => song?.id).distinct().listen((_) {
        _save();
      }),
      _handler.playbackState
          .map((state) => state.playing)
          .distinct()
          .listen((_) => _save()),
      _handler.positionStream
          .where((position) => (position - _savedPosition).abs() >= saveEvery)
          .listen((_) => _save()),
    ]);
  }

  Future<void> _restore() async {
    final last = _lastQueue.read();
    if (last == null) return;
    try {
      final songs = await _catalog.songsByIds(last.songIds);
      // The songs are known, but they cannot be loaded now either.
      if (_catalog.usesSavedCopy) return;
      // The user may have chosen something else in the meantime.
      if (_isDisposed || _handler.queue.value.isNotEmpty) return;
      // Songs that are gone from the server move the others forward.
      final known = {for (final song in songs) song.id};
      await _handler.prepareSongs(
        songs,
        index: last.songIds.take(last.index).where(known.contains).length,
        position: known.contains(last.songIds[last.index])
            ? last.position
            : Duration.zero,
      );
    } on ApiException catch (error) {
      _log.info('The last queue was not put back', error);
    } catch (error, stack) {
      // Whatever it was, what is played from now on is still remembered.
      _log.warning('The last queue was not put back', error, stack);
    }
  }

  void _save() {
    final songs = _handler.queue.value;
    final index = _handler.currentIndex;
    // An empty queue is kept out: swiping the app away empties it as well.
    if (songs.isEmpty || index == null || index >= songs.length) return;
    _savedPosition = _handler.position;
    _lastQueue.save((
      songIds: [for (final song in songs) song.id],
      index: index,
      position: _savedPosition,
    ));
  }

  void dispose() {
    _isDisposed = true;
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
  }
}
