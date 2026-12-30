import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playlists_view_model.dart';
import 'package:mmusic/ui/core/widgets/add_to_playlist.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';

/// The user's playlists, newest first.
class PlaylistsView extends ConsumerWidget {
  const PlaylistsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.read(playlistsViewModelProvider.notifier);
    return PageScaffold(
      title: context.l10n.playlists,
      actions: [
        IconButton(
          tooltip: context.l10n.newPlaylist,
          onPressed: () => createPlaylist(context, ref),
          icon: const Icon(Icons.add),
        ),
      ],
      body: LoaderView(
        value: ref.watch(playlistsViewModelProvider),
        onRetry: () => playlists.reload().ignore(),
        emptyText: context.l10n.noPlaylists,
        emptyHint: context.l10n.noPlaylistsHint,
        builder: (context, all) => RefreshIndicator(
          onRefresh: () => refreshWithNotice(context, playlists.reload),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 30),
            itemCount: all.length,
            itemBuilder: (context, index) => ListTile(
              leading: const Icon(
                Icons.queue_music,
                size: 32,
                color: AppColors.accent,
              ),
              title: Text(
                all[index].name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                context.l10n.songCount(all[index].songIds.length),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              onTap: () => context.go(Routes.playlist(all[index].id)),
            ),
          ),
        ),
      ),
    );
  }
}
