import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/catalog_tiles.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/player_deck.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/library/view_model/recent_songs_view_model.dart';

class LibraryView extends ConsumerWidget {
  const LibraryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogue = ref.watch(catalogueViewModelProvider);
    void retry() => ref.invalidate(catalogueViewModelProvider);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 5,
          leadingWidth: 70,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Image.asset('assets/img/logo_app.png'),
          ),
          title: Text(
            context.l10n.yourLibrary,
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tabBar(context),
            Expanded(
              child: TabBarView(
                children: [
                  const _MyLibrary(),
                  LoaderView(
                    value: catalogue,
                    onRetry: retry,
                    builder: (context, all) => all.artists.isEmpty
                        ? EmptyText(context.l10n.noArtists)
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            itemCount: all.artists.length,
                            itemBuilder: (_, index) =>
                                ArtistTile(all.artists[index]),
                          ),
                  ),
                  LoaderView(
                    value: catalogue,
                    onRetry: retry,
                    builder: (context, all) => all.albums.isEmpty
                        ? EmptyText(context.l10n.noAlbums)
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 15),
                            itemCount: all.albums.length,
                            itemBuilder: (_, index) =>
                                AlbumTile(all.albums[index]),
                          ),
                  ),
                ],
              ),
            ),
            const PlayerDeck(),
          ],
        ),
      ),
    );
  }

  Widget _tabBar(BuildContext context) {
    const style = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
    return SizedBox(
      height: kToolbarHeight,
      child: TabBar(
        isScrollable: true,
        indicatorPadding: const EdgeInsets.all(5),
        labelColor: AppColors.primary,
        labelStyle: style,
        unselectedLabelColor: AppColors.text,
        unselectedLabelStyle: style,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary, width: 2),
        ),
        tabs: [
          Tab(text: context.l10n.library),
          Tab(text: context.l10n.artists),
          Tab(text: context.l10n.albums),
        ],
      ),
    );
  }
}

/// Favourites and what was played recently.
class _MyLibrary extends ConsumerWidget {
  const _MyLibrary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 20),
      children: [
        LibraryAction(
          icon: Icons.favorite_border,
          label: context.l10n.likedSongs,
          onTap: () => context.go(Routes.favourites),
        ),
        LibraryAction(
          icon: Icons.queue_music,
          label: context.l10n.playlists,
          onTap: () => context.go(Routes.playlists),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Image.asset('assets/img/sort.png', width: 17, height: 13),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  context.l10n.recentlyPlayed,
                  style: const TextStyle(
                    color: AppColors.sectionTitle,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        LoaderView(
          value: ref.watch(recentSongsProvider),
          onRetry: () => ref.invalidate(catalogueViewModelProvider),
          emptyText: context.l10n.noHistory,
          builder: (context, songs) => Column(
            children: [
              for (final (index, song) in songs.indexed)
                SongTile(
                  song: song,
                  onTap: () => ref
                      .read(playbackViewModelProvider.notifier)
                      .playSongs(songs, index: index),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A round icon with a label.
class LibraryAction extends StatelessWidget {
  const LibraryAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColors.accentLight, AppColors.accent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Icon(icon, size: 24, color: AppColors.background),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
