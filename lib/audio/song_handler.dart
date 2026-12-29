import 'dart:async';

import 'package:audio_service/audio_service.dart';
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
  bool get hasNext => _player.hasNext;
  bool get hasPrevious => _player.hasPrevious;

  /// Indices in [queue], in the order they will be played.
  List<int> get playOrder => _player.effectiveIndices;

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
      if (_player.currentIndex != start) {
        await _player.seek(Duration.zero, index: start);
      }
      return play();
    }
    if (await _load(playable, start)) await play();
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
      playable,
      start < playable.length ? start : 0,
      position: position,
    );
  }

  /// Where the song at [index] ends up once unplayable songs are left out.
  static int _playableBefore(List<Song> songs, int index) =>
      songs.take(index).where((song) => _urlOf(song) != null).length;

  Future<bool> _load(
    List<Song> songs,
    int start, {
    Duration position = Duration.zero,
  }) async {
    final sources = songs.map(_sourceOf).toList();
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
      return true;
    } on PlayerInterruptedException {
      return false; // Another song was chosen in the meantime.
    } on PlayerException {
      _errors.add(null);
      // The player moves on to the next song by itself.
      return start + 1 < songs.length ||
          (_player.loopMode == LoopMode.all && songs.length > 1);
    } finally {
      // Unless a newer playlist is being loaded by now.
      if (identical(_starting, starting)) {
        _starting = null;
        _publishCurrentItem();
        _publishState();
      }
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
    final current = _player.currentIndex;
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
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() => _player.seekToNext();

  /// Goes back to the start of the song first, as music players do.
  @override
  Future<void> skipToPrevious() async {
    if (_player.position > const Duration(seconds: 3) || !hasPrevious) {
      await _player.seek(Duration.zero);
    } else {
      await _player.seekToPrevious();
    }
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    await _player.seek(Duration.zero, index: index);
    await play();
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

  void _onSequenceState(SequenceState state) {
    queue.add(state.sequence.map(_itemOf).toList());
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
    mediaItem.add(_itemOf(source).copyWith(duration: source.duration));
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

  static MediaItem _itemOf(IndexedAudioSource source) =>
      source.tag as MediaItem;

  static IndexedAudioSource _sourceOf(Song song) =>
      AudioSource.uri(Uri.parse(_urlOf(song)!), tag: mediaItemOf(song));

  static MediaItem mediaItemOf(Song song) {
    final artUrl = AppConfig.mediaUrl(song.image);
    return MediaItem(
      id: song.id,
      title: song.name,
      artist: song.artistName.isEmpty ? null : song.artistName,
      artUri: artUrl == null ? null : Uri.tryParse(artUrl),
      extras: {'lyrics': song.lyrics},
    );
  }
}

extension SongMediaItem on MediaItem {
  String get lyrics => extras?['lyrics'] as String? ?? '';
}
