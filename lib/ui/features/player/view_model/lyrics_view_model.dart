import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/lyrics.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';

/// The lines of the current song that follow the music. Empty when it only has
/// plain lyrics, or none.
final syncedLyricsProvider = Provider.autoDispose<List<LyricLine>>(
  (ref) => parseSyncedLyrics(
    ref.watch(
      playbackViewModelProvider.select((it) => it.song?.syncedLyrics ?? ''),
    ),
  ),
);

/// Index of the line being sung, or -1 before the first one. The position
/// changes several times a second, this only with the next line.
final currentLyricLineProvider = Provider.autoDispose<int>(
  (ref) => lyricLineAt(
    ref.watch(syncedLyricsProvider),
    ref.watch(playbackPositionProvider).value ?? Duration.zero,
  ),
);
