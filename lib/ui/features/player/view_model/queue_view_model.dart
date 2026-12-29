import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/audio/song_handler.dart';

/// [index] is where the song is in the queue, which is not where it is in the
/// play order while shuffling.
typedef QueueEntry = ({int index, MediaItem song, bool isCurrent});

final queueViewModelProvider =
    NotifierProvider.autoDispose<QueueViewModel, List<QueueEntry>>(
      QueueViewModel.new,
    );

/// The queue in the order it will be played.
class QueueViewModel extends Notifier<List<QueueEntry>> {
  SongHandler get _handler => ref.read(songHandlerProvider);

  @override
  List<QueueEntry> build() {
    final handler = ref.watch(songHandlerProvider);
    final subscription = handler.queue.listen((_) => state = _read(handler));
    ref.onDispose(subscription.cancel);
    return _read(handler);
  }

  static List<QueueEntry> _read(SongHandler handler) {
    final songs = handler.queue.value;
    return [
      for (final index in handler.playOrder)
        if (index < songs.length)
          (
            index: index,
            song: songs[index],
            isCurrent: index == handler.currentIndex,
          ),
    ];
  }

  Future<void> play(QueueEntry entry) => _handler.skipToQueueItem(entry.index);

  Future<void> remove(QueueEntry entry) =>
      _handler.removeQueueItemAt(entry.index);

  /// Only while not shuffling, when the queue is in play order.
  Future<void> move(int from, int to) async {
    if (from == to || from >= state.length || to >= state.length) return;
    // Shown at once: the player answers a moment later.
    final entries = [...state];
    entries.insert(to, entries.removeAt(from));
    state = entries;
    await _handler.moveQueueItem(from, to);
  }
}
