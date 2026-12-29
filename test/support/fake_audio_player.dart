import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';

/// Keeps a playlist like the real player, without sound. Streams deliver
/// synchronously.
class FakeAudioPlayer extends Fake implements AudioPlayer {
  final _sequenceStates = StreamController<SequenceState>.broadcast(sync: true);
  final _playing = StreamController<bool>.broadcast(sync: true);
  final _processing = StreamController<ProcessingState>.broadcast(sync: true);
  final _errors = StreamController<PlayerException>.broadcast(sync: true);
  final _durations = StreamController<Duration?>.broadcast(sync: true);
  final _positions = StreamController<Duration>.broadcast(sync: true);

  /// Thrown by the next [setAudioSources].
  Object? failWith;
  int loads = 0;

  /// The order given with the last playlist, kept up to date like the real
  /// player does.
  ShuffleOrder? shuffleOrder;

  List<IndexedAudioSource> _sources = [];
  int? _index;

  List<String> get ids => [
    for (final source in _sources) (source.tag as MediaItem).id,
  ];

  /// Like the player does once it has read the file of the current song.
  void setDuration(Duration value) {
    _sources[_index!].duration = value;
    _durations.add(value);
  }

  @override
  bool playing = false;
  @override
  ProcessingState processingState = ProcessingState.idle;
  @override
  LoopMode loopMode = LoopMode.off;
  @override
  bool shuffleModeEnabled = false;
  @override
  Duration position = Duration.zero;
  @override
  Duration get bufferedPosition => Duration.zero;
  @override
  double get speed => 1;
  @override
  int? get currentIndex => _index;

  /// Shuffling reverses the playlist.
  @override
  List<int> get shuffleIndices => [
    for (var i = _sources.length - 1; i >= 0; i--) i,
  ];
  @override
  List<int> get effectiveIndices => shuffleModeEnabled
      ? shuffleIndices
      : [for (var i = 0; i < _sources.length; i++) i];

  int? _neighbour(int step) {
    if (_index == null || _sources.isEmpty) return null;
    final order = effectiveIndices;
    final at = order.indexOf(_index!) + step;
    if (loopMode == LoopMode.all) return order[at % order.length];
    return at < 0 || at >= order.length ? null : order[at];
  }

  @override
  bool get hasNext => _neighbour(1) != null;
  @override
  bool get hasPrevious => _neighbour(-1) != null;

  @override
  SequenceState get sequenceState => SequenceState(
    sequence: _sources,
    currentIndex: _index,
    shuffleIndices: shuffleIndices,
    shuffleModeEnabled: shuffleModeEnabled,
    loopMode: loopMode,
  );
  @override
  Stream<SequenceState> get sequenceStateStream => _sequenceStates.stream;
  @override
  Stream<Duration?> get durationStream => _durations.stream;
  @override
  Stream<PlaybackEvent> get playbackEventStream => const Stream.empty();
  @override
  Stream<bool> get playingStream => _playing.stream;
  @override
  Stream<ProcessingState> get processingStateStream => _processing.stream;
  @override
  Stream<PlayerException> get errorStream => _errors.stream;
  @override
  Stream<Duration> get positionStream => _positions.stream;

  /// Playback has come this far.
  void tick(Duration position) {
    this.position = position;
    _positions.add(position);
  }

  void setProcessingState(ProcessingState state) {
    processingState = state;
    _processing.add(state);
  }

  void emitError() => _errors.add(PlayerException(0, 'gone', null));

  void _changed() => _sequenceStates.add(sequenceState);

  @override
  Future<Duration?> setAudioSources(
    List<AudioSource> audioSources, {
    bool preload = true,
    int? initialIndex,
    Duration? initialPosition,
    ShuffleOrder? shuffleOrder,
  }) async {
    loads++;
    this.shuffleOrder = shuffleOrder?..insert(0, audioSources.length);
    _sources = audioSources.cast<IndexedAudioSource>().toList();
    // The real player announces the new playlist with the old index first.
    _changed();
    _index = initialIndex ?? 0;
    position = initialPosition ?? Duration.zero;
    _changed();
    final failure = failWith;
    failWith = null;
    if (failure != null) {
      setProcessingState(ProcessingState.idle);
      throw failure;
    }
    if (preload) setProcessingState(ProcessingState.ready);
    return null;
  }

  @override
  Future<void> play() async {
    playing = true;
    if (processingState == ProcessingState.idle) {
      setProcessingState(ProcessingState.ready);
    }
    _playing.add(true);
  }

  @override
  Future<void> pause() async {
    playing = false;
    _playing.add(false);
  }

  @override
  Future<void> stop() async {
    await pause();
    setProcessingState(ProcessingState.idle);
  }

  @override
  Future<void> seek(Duration? position, {int? index}) async {
    this.position = position ?? Duration.zero;
    if (index != null) _index = index;
    _positions.add(this.position);
    _changed();
  }

  @override
  Future<void> seekToNext() async {
    if (hasNext) await seek(Duration.zero, index: _neighbour(1));
  }

  @override
  Future<void> seekToPrevious() async {
    if (hasPrevious) await seek(Duration.zero, index: _neighbour(-1));
  }

  @override
  Future<void> setLoopMode(LoopMode mode) async {
    loopMode = mode;
    _changed();
  }

  @override
  Future<void> setShuffleModeEnabled(bool enabled) async {
    shuffleModeEnabled = enabled;
    _changed();
  }

  @override
  Future<void> shuffle() async => _changed();

  @override
  Future<void> addAudioSource(AudioSource audioSource) =>
      insertAudioSource(_sources.length, audioSource);

  @override
  Future<void> insertAudioSource(int index, AudioSource audioSource) async {
    _sources.insert(index, audioSource as IndexedAudioSource);
    shuffleOrder?.insert(index, 1);
    _changed();
  }

  @override
  Future<void> removeAudioSourceAt(int index) async {
    _sources.removeAt(index);
    if (index < _index!) _index = _index! - 1;
    _changed();
  }

  @override
  Future<void> moveAudioSource(int currentIndex, int newIndex) async {
    final current = _sources[_index!];
    _sources.insert(newIndex, _sources.removeAt(currentIndex));
    _index = _sources.indexOf(current);
    _changed();
  }

  @override
  Future<void> clearAudioSources() async {
    _sources = [];
    _index = null;
    _changed();
  }
}
