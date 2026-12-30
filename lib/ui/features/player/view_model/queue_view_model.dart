import 'package:audio_service/audio_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/repositories/last_queue_repository.dart';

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
    final subscription = handler.playOrderStream.listen(
      (_) => state = _read(handler),
    );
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

  /// Answers what puts the song back, or null when the queue is empty now.
  Future<Future<void> Function()?> remove(QueueEntry entry) async {
    // Read first: the sheet, and this with it, goes away with the last song.
    final handler = _handler;
    final lastQueue = ref.read(lastQueueRepositoryProvider);
    final removed = await handler.take(entry.index);
    // Emptied on purpose, so there is nothing to continue with next time.
    if (handler.queue.value.isEmpty) lastQueue.clear();
    return removed == null ? null : () => handler.putBack(removed);
  }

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
