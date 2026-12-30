import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mmusic/audio/queue_shuffle_order.dart';
import 'package:mmusic/config/app_config.dart';
import 'package:mmusic/data/models/song.dart';

/// Starting the audio service is asynchronous, so `main` does it once and
/// overrides this provider with the result.
final songHandlerProvider = Provider<SongHandler>(
  (ref) => throw UnimplementedError('Override songHandlerProvider'),
);

/// A song that was taken out of the queue, and where it was: its [index] there,
/// and the index of the song it was played [after].
typedef RemovedSong = ({Song song, int index, int after});

/// Plays songs and publishes the state to the UI and the system controls.
///
/// The playlist of the [AudioPlayer] is the only source of truth: [queue] and
/// [mediaItem] are derived from it. A [MediaItem]'s id is the song's id.
class SongHandler extends BaseAudioHandler with SeekHandler {
  SongHandler({AudioPlayer? player})
    : _player = player ?? AudioPlayer(maxSkipsOnError: 3) {
    _subscriptions = [
      _player.sequenceStateStream.listen(_onSequenceState),
      _player.durationStream.listen((_) => _publishCurrentItem()),
      _player.playbackEventStream.listen((_) => _publishState()),
      _player.playingStream.listen((_) => _publishState()),
      _player.processingStateStream
          .where((state) => state == ProcessingState.completed)
          .listen((_) => _rewindAtTheEnd()),
      _player.errorStream.listen((_) => _errors.add(null)),
    ];
  }

  final AudioPlayer _player;
  late final List<StreamSubscription<void>> _subscriptions;
  final _errors = StreamController<void>.broadcast();
  QueueShuffleOrder _shuffleOrder = QueueShuffleOrder();

  /// Emits when a song could not be loaded or played.
  Stream<void> get errors => _errors.stream;

  Stream<Duration> get positionStream => _player.positionStream;

  /// How far the current song is.
  Duration get position => _player.position;

  /// Whether there is a song after or before the current one, taking shuffle
  /// and repeat into account.
  bool get hasNext => _neighbour(1) != null;
  bool get hasPrevious => _neighbour(-1) != null;

  /// Index of the song [step] places further in the play order. The player's
  /// own answer is the current song itself while that repeats.
  int? _neighbour(int step) {
    final order = _player.effectiveIndices;
    final at = order.indexOf(currentIndex ?? -1);
    if (at < 0) return null;
    final to = at + step;
    if (_player.loopMode == LoopMode.all) return order[to % order.length];
    return to < 0 || to >= order.length ? null : order[to];
  }

  /// Indices in [queue], in the order they will be played.
  List<int> get playOrder => _player.effectiveIndices;

  /// Emits when the queue, its play order or the current song changes.
  Stream<void> get playOrderStream => _player.sequenceStateStream;

  /// Index in [queue] of the current song.
  int? get currentIndex {
    final index = _starting == null
        ? -1
        : _player.sequenceState.sequence.indexOf(_starting!);
    return index < 0 ? _player.currentIndex : index;
  }

  /// The song a new playlist starts at, while that playlist is being loaded.
  /// The player pairs the new playlist with the old index until then, which
  /// would announce, and add to the history, a song that nobody chose.
  IndexedAudioSource? _starting;

  /// Whether to play once the playlist being loaded is ready.
  bool _playWhenLoaded = false;

  /// Whether a song was chosen that starts as soon as it has loaded.
  bool get isStarting =>
      _playWhenLoaded && _player.processingState == ProcessingState.loading;

  /// Plays [songs] starting at [index]. When these songs are the queue already,
  /// it moves to [index], and leaves the current song alone if it is that one.
  Future<void> playSongs(List<Song> songs, {int index = 0}) async {
    if (songs.isEmpty) return;
    if (_urlOf(songs[index]) == null) {
      _errors.add(null);
      return;
    }
    final playable = songs.where((song) => _urlOf(song) != null).toList();
    final start = _playableBefore(songs, index);
    // An idle player has nothing loaded, for example after an error.
    if (_isQueue(playable) && _player.processingState != ProcessingState.idle) {
      return currentIndex == start ? play() : _moveTo(start, thenPlay: true);
    }
    await _load(playable.map(_sourceOf).toList(), start, thenPlay: true);
  }

  Future<void> _moveTo(int index, {bool thenPlay = false}) async {
    if (_player.processingState == ProcessingState.loading) {
      // The player ignores a seek until the first song has loaded, which can
      // take long on a slow network. Loading again replaces that one.
      final sources = [
        for (final source
            in _player.sequenceState.sequence.cast<UriAudioSource>())
          AudioSource.uri(source.uri, tag: source.tag),
      ];
      return _load(sources, index, thenPlay: thenPlay || _playWhenLoaded);
    }
    await _player.seek(Duration.zero, index: index);
    if (thenPlay) await play();
  }

  /// Puts [songs] in the queue, ready to continue at [position] of the song at
  /// [index], without playing them.
  Future<void> prepareSongs(
    List<Song> songs, {
    int index = 0,
    Duration position = Duration.zero,
  }) async {
    final playable = songs.where((song) => _urlOf(song) != null).toList();
    if (playable.isEmpty) return;
    final start = _playableBefore(songs, index);
    // Loaded right away: only then does the player know its song and position.
    await _load(
      playable.map(_sourceOf).toList(),
      start < playable.length ? start : 0,
      position: position,
      thenPlay: false,
    );
  }

  /// Where the song at [index] ends up once unplayable songs are left out.
  static int _playableBefore(List<Song> songs, int index) =>
      songs.take(index).where((song) => _urlOf(song) != null).length;

  Future<void> _load(
    List<IndexedAudioSource> sources,
    int start, {
    required bool thenPlay,
    Duration position = Duration.zero,
  }) async {
    _playWhenLoaded = thenPlay;
    final starting = _starting = sources[start];
    try {
      await _player.setAudioSources(
        sources,
        initialIndex: start,
        initialPosition: position,
        shuffleOrder: _shuffleOrder = QueueShuffleOrder(),
      );
      // The previous playlist may have been shuffled.
      if (_player.shuffleModeEnabled) await _player.shuffle();
    } on PlayerInterruptedException {
      return; // Another song was chosen in the meantime.
    } on PlayerException {
      _errors.add(null);
      // The player moves on to the next song by itself.
      final canGoOn =
          start + 1 < sources.length ||
          (_player.loopMode == LoopMode.all && sources.length > 1);
      if (!canGoOn) _playWhenLoaded = false;
    } finally {
      // Unless a newer playlist is being loaded by now.
      if (identical(_starting, starting)) {
        _starting = null;
        _publishCurrentItem();
        _publishState();
      }
    }
    if (_playWhenLoaded) {
      _playWhenLoaded = false;
      await play();
    }
  }

  /// Plays [song] after the current one, also when shuffling. Like
  /// [addToQueue], starts it when the queue is empty, and answers whether the
  /// song can be played at all.
  Future<bool> playNext(Song song) => _enqueue(song, atEnd: false);

  /// Plays [song] after everything else in the queue.
  Future<bool> addToQueue(Song song) => _enqueue(song, atEnd: true);

  Future<bool> _enqueue(Song song, {required bool atEnd}) async {
    if (_urlOf(song) == null) {
      _errors.add(null);
      return false;
    }
    final current = currentIndex;
    if (queue.value.isEmpty || current == null) {
      await playSongs([song]);
      return true;
    }
    _shuffleOrder.insertAfter = atEnd ? null : current;
    await (atEnd
        ? _player.addAudioSource(_sourceOf(song))
        : _player.insertAudioSource(current + 1, _sourceOf(song)));
    return true;
  }

  @override
  Future<void> removeQueueItemAt(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    if (queue.value.length == 1) return stop();
    await _player.removeAudioSourceAt(index);
  }

  /// Removes like [removeQueueItemAt], and answers what [putBack] needs to undo
  /// that. Null for the only song: without it there is no queue to go back to.
  Future<RemovedSong?> take(int index) async {
    if (index < 0 || index >= queue.value.length) return null;
    if (queue.value.length == 1) {
      await stop();
      return null;
    }
    final song = _songOf(_player.sequenceState.sequence[index]);
    final order = playOrder;
    final place = order.indexOf(index);
    final before = place <= 0 ? null : order[place - 1];
    await _player.removeAudioSourceAt(index);
    return (
      song: song,
      index: index,
      after: before == null
          ? QueueShuffleOrder.atStart
          // The songs behind the removed one have moved up.
          : (before > index ? before - 1 : before),
    );
  }

  /// Does not start the song, not even when it was playing before.
  Future<void> putBack(RemovedSong removed) async {
    final length = queue.value.length;
    if (length == 0) return;
    _shuffleOrder.insertAfter = removed.after < length ? removed.after : null;
    await _player.insertAudioSource(
      removed.index.clamp(0, length),
      _sourceOf(removed.song),
    );
  }

  /// Moves within [queue]; the order is another one while shuffling.
  Future<void> moveQueueItem(int from, int to) {
    _shuffleOrder.insertAfter = null;
    return _player.moveAudioSource(from, to);
  }

  @override
  Future<void> play() async {
    // Completes only when playback ends.
    unawaited(_player.play().catchError((Object _) => _errors.add(null)));
  }

  @override
  Future<void> pause() {
    _playWhenLoaded = false;
    return _player.pause();
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() async {
    if (_neighbour(1) case final next?) await _moveTo(next);
  }

  /// Goes back to the start of the song first, as music players do.
  @override
  Future<void> skipToPrevious() async {
    final previous = _neighbour(-1);
    if (_player.position > const Duration(seconds: 3) || previous == null) {
      await _player.seek(Duration.zero);
    } else {
      await _moveTo(previous);
    }
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    await _moveTo(index, thenPlay: true);
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    await _player.setLoopMode(switch (repeatMode) {
      AudioServiceRepeatMode.none => LoopMode.off,
      AudioServiceRepeatMode.one => LoopMode.one,
      AudioServiceRepeatMode.all ||
      AudioServiceRepeatMode.group => LoopMode.all,
    });
    _publishState();
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final enabled = shuffleMode != AudioServiceShuffleMode.none;
    if (enabled) await _player.shuffle();
    await _player.setShuffleModeEnabled(enabled);
    _publishState();
  }

  /// Off, the whole queue, one song, and off again.
  Future<void> cycleRepeatMode() =>
      setRepeatMode(switch (playbackState.value.repeatMode) {
        AudioServiceRepeatMode.none => AudioServiceRepeatMode.all,
        AudioServiceRepeatMode.all ||
        AudioServiceRepeatMode.group => AudioServiceRepeatMode.one,
        AudioServiceRepeatMode.one => AudioServiceRepeatMode.none,
      });

  Future<void> toggleShuffle() => setShuffleMode(
    playbackState.value.shuffleMode == AudioServiceShuffleMode.none
        ? AudioServiceShuffleMode.all
        : AudioServiceShuffleMode.none,
  );

  /// Ends playback and empties the queue.
  @override
  Future<void> stop() async {
    _playWhenLoaded = false;
    await _player.stop();
    await _player.clearAudioSources();
    await super.stop();
  }

  /// The app was swiped away: keep playing, but do not linger when paused.
  @override
  Future<void> onTaskRemoved() async {
    if (!_player.playing) await stop();
  }

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _errors.close();
    await _player.dispose();
  }

  Future<void> _rewindAtTheEnd() async {
    await _player.pause();
    final order = _player.effectiveIndices;
    await _player.seek(Duration.zero, index: order.firstOrNull);
  }

  bool _isQueue(List<Song> songs) {
    final items = queue.value;
    if (items.length != songs.length) return false;
    for (var i = 0; i < items.length; i++) {
      if (items[i].id != songs[i].id) return false;
    }
    return true;
  }

  /// What [queue] was last made from.
  List<IndexedAudioSource> _queued = const [];

  /// What stands for a source in [queue] stays the same object for as long as
  /// the source is there: the same song can be in the queue twice, so nothing
  /// else tells a screen which row is gone.
  final _items = Expando<MediaItem>();

  void _onSequenceState(SequenceState state) {
    // This also runs for every new song, and each update of the queue sends all
    // of it to the system.
    if (!listEquals(state.sequence, _queued)) {
      _queued = [...state.sequence];
      queue.add([
        for (final source in _queued) _items[source] ??= _itemOf(source),
      ]);
    }
    _publishCurrentItem();
    _publishState();
  }

  void _publishCurrentItem() {
    final index = currentIndex;
    final sequence = _player.sequenceState.sequence;
    final source = index == null || index >= sequence.length
        ? null
        : sequence[index];
    if (source == null) {
      mediaItem.add(null);
      return;
    }
    mediaItem.add(
      _itemOf(source).copyWith(
        duration: source.duration,
        extras: {
          _lyricsKey: _songOf(source).lyrics,
          _syncedLyricsKey: _songOf(source).syncedLyrics,
        },
      ),
    );
  }

  void _publishState() {
    final playing = _player.playing;
    playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: switch (_player.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: currentIndex,
        repeatMode: switch (_player.loopMode) {
          LoopMode.off => AudioServiceRepeatMode.none,
          LoopMode.one => AudioServiceRepeatMode.one,
          LoopMode.all => AudioServiceRepeatMode.all,
        },
        shuffleMode: _player.shuffleModeEnabled
            ? AudioServiceShuffleMode.all
            : AudioServiceShuffleMode.none,
      ),
    );
  }

  static String? _urlOf(Song song) => AppConfig.mediaUrl(song.audio);

  static Song _songOf(IndexedAudioSource source) => source.tag as Song;

  static IndexedAudioSource _sourceOf(Song song) =>
      AudioSource.uri(Uri.parse(_urlOf(song)!), tag: song);

  /// Without the lyrics: in a long queue they would add up to megabytes.
  static MediaItem _itemOf(IndexedAudioSource source) {
    final song = _songOf(source);
    final artUrl = AppConfig.mediaUrl(song.image);
    return MediaItem(
      id: song.id,
      title: song.name,
      artist: song.artistName.isEmpty ? null : song.artistName,
      artUri: artUrl == null ? null : Uri.tryParse(artUrl),
    );
  }
}

const _lyricsKey = 'lyrics';
const _syncedLyricsKey = 'syncedLyrics';

/// Only [SongHandler.mediaItem], the current song, has its lyrics.
extension SongMediaItem on MediaItem {
  String get lyrics => extras?[_lyricsKey] as String? ?? '';

  /// An LRC text, or empty.
  String get syncedLyrics => extras?[_syncedLyricsKey] as String? ?? '';
}
