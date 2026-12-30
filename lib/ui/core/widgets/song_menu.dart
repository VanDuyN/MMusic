import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/add_to_playlist.dart';
import 'package:mmusic/ui/core/widgets/share.dart';

/// The three dots of a song, and what can be done with it.
class SongMenuButton extends ConsumerWidget {
  const SongMenuButton({super.key, required this.song});

  final Song song;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final playback = ref.read(playbackViewModelProvider.notifier);
    final l10n = context.l10n;
    final action = await showModalBottomSheet<_SongAction>(
      context: context,
      backgroundColor: AppColors.darkGray,
      builder: (_) => _SongMenu(song: song),
    );
    if (action == null || !context.mounted) return;
    if (action == _SongAction.addToPlaylist) {
      return addToPlaylist(context, ref, song);
    }
    if (action == _SongAction.share) return shareSong(context, ref, song);
    // A song that cannot be played is reported by the player.
    final (isDone, notice) = action == _SongAction.playNext
        ? (await playback.playNext(song), l10n.willPlayNext)
        : (await playback.addToQueue(song), l10n.addedToQueue);
    if (isDone && context.mounted) showNotice(context, notice);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: context.l10n.songMenu,
      onPressed: () => _open(context, ref),
      icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
    );
  }
}

enum _SongAction { playNext, addToQueue, addToPlaylist, share }

class _SongMenu extends StatelessWidget {
  const _SongMenu({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                song.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: song.artistName.isEmpty
                  ? null
                  : Text(
                      song.artistName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
            ),
            for (final (action, icon, label) in [
              (_SongAction.playNext, Icons.playlist_play, l10n.playNext),
              (_SongAction.addToQueue, Icons.queue_music, l10n.addToQueue),
              (
                _SongAction.addToPlaylist,
                Icons.playlist_add,
                l10n.addToPlaylist,
              ),
              (_SongAction.share, Icons.share_outlined, l10n.shareSong),
            ])
              ListTile(
                leading: Icon(icon, color: AppColors.accent),
                title: Text(
                  label,
                  style: const TextStyle(color: AppColors.text),
                ),
                onTap: () => Navigator.of(context).pop(action),
              ),
          ],
        ),
      ),
    );
  }
}
