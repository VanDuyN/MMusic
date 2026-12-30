import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';

/// Plays [songs] from the first one that can be played.
class PlayAllButton extends ConsumerWidget {
  const PlayAllButton(this.songs, {super.key});

  final List<Song> songs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton.icon(
      onPressed: () {
        final first = songs.indexWhere((song) => song.audio.isNotEmpty);
        ref
            .read(playbackViewModelProvider.notifier)
            .playSongs(songs, index: first < 0 ? 0 : first);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryStrong,
        foregroundColor: AppColors.text,
        elevation: 0,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        shape: const StadiumBorder(),
      ),
      icon: const Icon(Icons.play_arrow_rounded),
      label: Text(context.l10n.playAll),
    );
  }
}
