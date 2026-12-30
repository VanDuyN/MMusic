import 'package:just_audio/just_audio.dart';

/// The default order puts a song added while shuffling at a random place. This
/// one puts it where the user asked for: after [insertAfter], or last.
class QueueShuffleOrder extends DefaultShuffleOrder {
  QueueShuffleOrder({super.random});

  /// For [insertAfter]: before everything else.
  static const atStart = -1;

  /// Index in the queue of the song that new songs follow. Null puts them after
  /// everything else.
  int? insertAfter;

  @override
  void insert(int index, int count) {
    final anchor = insertAfter;
    final found = anchor == null ? -1 : indices.indexOf(anchor);
    final position = switch (found) {
      _ when anchor == atStart => 0,
      < 0 => indices.length,
      _ => found + 1,
    };
    for (var i = 0; i < indices.length; i++) {
      if (indices[i] >= index) indices[i] += count;
    }
    indices.insertAll(position, [for (var i = 0; i < count; i++) index + i]);
  }
}
