import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/playlist.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/sharing_view_model.dart';

/// Sends a link to [song]. [context] is the button that asked for it.
Future<void> shareSong(BuildContext context, WidgetRef ref, Song song) async {
  final wasSent = await ref
      .read(sharingViewModelProvider)
      .sendSong(song, origin: _placeOf(context));
  if (!wasSent && context.mounted) {
    showNotice(context, context.l10n.linkCopied);
  }
}

/// Sends a link to a playlist, or closes the links that were sent. Says first
/// what a link gives away: until then only its owner sees the playlist.
class SharePlaylistButton extends ConsumerWidget {
  const SharePlaylistButton({super.key, required this.playlist});

  final Playlist playlist;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final sharing = ref.read(sharingViewModelProvider);
    final l10n = context.l10n;
    final isSending = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.darkGray,
      builder: (_) => _ShareMenu(playlist: playlist),
    );
    if (isSending == null || !context.mounted) return;
    try {
      if (isSending) {
        final wasSent = await sharing.sendPlaylist(
          playlist,
          origin: _placeOf(context),
        );
        if (wasSent || !context.mounted) return;
        showNotice(context, l10n.linkCopied);
      } else {
        await sharing.stopSharing(playlist);
        if (context.mounted) showNotice(context, l10n.sharingStopped);
      }
    } on ApiException catch (error) {
      if (context.mounted) showNotice(context, describeError(context, error));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: context.l10n.sharePlaylist,
      onPressed: () => _open(context, ref),
      icon: const Icon(Icons.share_outlined),
    );
  }
}

/// Closes with true to send a link, false to stop sharing.
class _ShareMenu extends StatelessWidget {
  const _ShareMenu({required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const subtitleStyle = TextStyle(color: AppColors.textSecondary);
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                playlist.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(l10n.sharePlaylistHint, style: subtitleStyle),
            ),
            ListTile(
              leading: const Icon(Icons.send_outlined, color: AppColors.accent),
              title: Text(
                l10n.sendLink,
                style: const TextStyle(color: AppColors.text),
              ),
              onTap: () => Navigator.of(context).pop(true),
            ),
            if (playlist.shareCode != null)
              ListTile(
                leading: const Icon(Icons.link_off, color: AppColors.accent),
                title: Text(
                  l10n.stopSharing,
                  style: const TextStyle(color: AppColors.text),
                ),
                subtitle: Text(l10n.stopSharingHint, style: subtitleStyle),
                onTap: () => Navigator.of(context).pop(false),
              ),
          ],
        ),
      ),
    );
  }
}

Rect? _placeOf(BuildContext context) {
  final box = context.findRenderObject();
  return box is RenderBox && box.hasSize
      ? box.localToGlobal(Offset.zero) & box.size
      : null;
}
