import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/core/widgets/play_all_button.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/songs/view_model/song_list_view_model.dart';

/// The songs of an album, an artist or a category, or one song, below the
/// cover.
class SongListView extends ConsumerWidget {
  const SongListView({super.key, required this.listKey});

  final SongListKey listKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = songListViewModelProvider(listKey);
    final value = ref.watch(provider);
    final header = ref.watch(songListHeaderProvider(listKey));
    final songs = value.value ?? const [];
    return PageScaffold(
      title: switch (listKey.kind) {
        SongListKind.song => context.l10n.song,
        SongListKind.album => context.l10n.album,
        SongListKind.artist => context.l10n.artist,
        SongListKind.category => context.l10n.category,
      },
      body: RefreshIndicator(
        onRefresh: () =>
            refreshWithNotice(context, ref.read(provider.notifier).refresh),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (header != null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 0),
                sliver: SliverToBoxAdapter(child: _Header(header)),
              ),
            if (songs.isEmpty)
              SliverToBoxAdapter(
                child: LoaderView(
                  value: value,
                  onRetry: () => ref.invalidate(provider),
                  emptyText: context.l10n.noSongs,
                  builder: (_, _) => const SizedBox.shrink(),
                ),
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                sliver: SliverToBoxAdapter(
                  child: Center(child: PlayAllButton(songs)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 30),
                sliver: SliverList.builder(
                  itemCount: songs.length,
                  itemBuilder: (context, index) => SongTile(
                    song: songs[index],
                    showArtist: listKey.kind != SongListKind.artist,
                    onTap: () => ref
                        .read(playbackViewModelProvider.notifier)
                        .playSongs(songs, index: index),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.header);

  final SongListHeader header;

  @override
  Widget build(BuildContext context) {
    // The songs are what the screen is for: they start on the first screenful.
    final side = math.min(220, MediaQuery.sizeOf(context).height * 0.3);
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Artwork(
            header.image,
            width: side.toDouble(),
            height: side.toDouble(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Semantics(
            header: true,
            child: Text(
              header.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        if (header.description.isNotEmpty)
          Text(
            header.description,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}
