import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/models/song.dart';

export 'package:mmusic/audio/song_handler.dart' show SongMediaItem;

/// What the player controls show.
typedef Playback = ({
  /// Null until something has been played.
  MediaItem? song,

  /// Zero until the player has read the file. Not taken from [song] by the
  /// screens: two media items with the same id count as equal, so a duration
  /// that arrives later would go unnoticed.
  Duration duration,
  bool isPlaying,

  /// Playing, or about to, but waiting for data.
  bool isWaiting,
  AudioServiceRepeatMode repeatMode,
  bool isShuffled,
  bool hasNext,
  bool hasPrevious,
});

final playbackViewModelProvider = NotifierProvider<PlaybackViewModel, Playback>(
  PlaybackViewModel.new,
);

/// Follows the player, which can also be controlled from the notification or a
/// headset, and passes on what the user does in the app.
class PlaybackViewModel extends Notifier<Playback> {
  SongHandler get _handler => ref.read(songHandlerProvider);

  @override
  Playback build() {
    final handler = ref.watch(songHandlerProvider);
    final subscriptions = [
      handler.mediaItem.listen((_) => state = _read(handler)),
      handler.playbackState.listen((_) => state = _read(handler)),
    ];
    ref.onDispose(() {
      for (final subscription in subscriptions) {
        subscription.cancel();
      }
    });
    return _read(handler);
  }

  static Playback _read(SongHandler handler) {
    final playback = handler.playbackState.value;
    return (
      song: handler.mediaItem.value,
      duration: handler.mediaItem.value?.duration ?? Duration.zero,
      isPlaying: playback.playing,
      isWaiting:
          handler.isStarting ||
          playback.playing &&
              (playback.processingState == AudioProcessingState.loading ||
                  playback.processingState == AudioProcessingState.buffering),
      repeatMode: playback.repeatMode,
      isShuffled: playback.shuffleMode != AudioServiceShuffleMode.none,
      hasNext: handler.hasNext,
      hasPrevious: handler.hasPrevious,
    );
  }

  /// Replaces the queue with [songs] and starts at [index].
  Future<void> playSongs(List<Song> songs, {int index = 0}) =>
      _handler.playSongs(songs, index: index);

  /// Both answer false when [song] has nothing to play.
  Future<bool> playNext(Song song) => _handler.playNext(song);
  Future<bool> addToQueue(Song song) => _handler.addToQueue(song);

  Future<void> togglePlaying() =>
      state.isPlaying ? _handler.pause() : _handler.play();

  Future<void> skipToNext() => _handler.skipToNext();
  Future<void> skipToPrevious() => _handler.skipToPrevious();
  Future<void> seek(Duration position) => _handler.seek(position);
  Future<void> cycleRepeatMode() => _handler.cycleRepeatMode();
  Future<void> toggleShuffle() => _handler.toggleShuffle();
}

/// How far the current song is. Apart from [Playback] because it changes
/// several times a second.
final playbackPositionProvider = StreamProvider.autoDispose<Duration>(
  (ref) => ref.watch(songHandlerProvider).positionStream,
);

/// How many songs could not be played so far; a new number is a new failure.
final playbackErrorCountProvider = StreamProvider<int>((ref) {
  var count = 0;
  return ref.watch(songHandlerProvider).errors.map((_) => ++count);
});
