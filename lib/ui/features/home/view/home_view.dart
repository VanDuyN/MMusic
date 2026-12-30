import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/section_title.dart';
import 'package:mmusic/ui/features/home/view_model/for_you_view_model.dart';
import 'package:mmusic/ui/features/home/widgets/app_drawer.dart';
import 'package:mmusic/ui/features/home/widgets/home_cards.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: _appBar(context, ref),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary30,
              Colors.transparent,
              Colors.transparent,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: LoaderView(
                value: ref.watch(catalogueViewModelProvider),
                onRetry: () => ref.invalidate(catalogueViewModelProvider),
                skeleton: const _HomeSkeleton(),
                builder: (_, catalogue) => RefreshIndicator(
                  onRefresh: () => refreshWithNotice(
                    context,
                    ref.read(catalogueViewModelProvider.notifier).refresh,
                  ),
                  child: _Sections(catalogue),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  AppBar _appBar(BuildContext context, WidgetRef ref) {
    final name = ref.watch(
      sessionViewModelProvider.select((session) => session.user?.name ?? ''),
    );
    return AppBar(
      titleSpacing: 0,
      leadingWidth: 70,
      backgroundColor: AppColors.primary30,
      elevation: 0,
      leading: const _ProfileButton(),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name.isEmpty ? 'MMusic' : context.l10n.welcomeBack,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            name.isEmpty ? context.l10n.guestGreeting : name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: context.l10n.notifications,
          onPressed: () => context.push<void>(Routes.notifications),
          icon: Image.asset('assets/img/bell_tab.png', width: 25, height: 25),
        ),
        IconButton(
          tooltip: context.l10n.settings,
          onPressed: () => context.push<void>(Routes.settings),
          icon: Image.asset(
            'assets/img/setting_tab.png',
            width: 25,
            height: 25,
          ),
        ),
      ],
    );
  }
}

/// The user's picture. Opens the drawer.
class _ProfileButton extends ConsumerWidget {
  const _ProfileButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(
      sessionViewModelProvider.select((session) => session.user?.image ?? ''),
    );
    return IconButton(
      tooltip: context.l10n.openMenu,
      onPressed: () => Scaffold.of(context).openDrawer(),
      icon: CircleAvatar(
        radius: 49,
        backgroundColor: AppColors.primary,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: ClipOval(child: Artwork(image, width: 35, height: 35)),
        ),
      ),
    );
  }
}

const _sectionsPadding = EdgeInsets.only(top: 24, bottom: 16);

const _albumGrid = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  mainAxisExtent: 76,
);

/// [_Sections] before anything is known but the titles.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      padding: _sectionsPadding,
      children: [
        SectionTitle(context.l10n.topAlbums),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          primary: false,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: _albumGrid,
          itemCount: 6,
          itemBuilder: (_, _) =>
              const Padding(padding: EdgeInsets.all(4), child: SkeletonBlock()),
        ),
        const SizedBox(height: 20),
        SectionTitle(context.l10n.suggestedCategories),
        const SizedBox(height: 8),
        const _SkeletonCovers(size: 150, top: 30),
        const SizedBox(height: 34),
        SectionTitle(context.l10n.forYou),
        const SizedBox(height: 8),
        const _SkeletonCovers(size: 182),
      ],
    );
  }
}

/// The covers of a row that scrolls sideways.
class _SkeletonCovers extends StatelessWidget {
  const _SkeletonCovers({required this.size, this.top = 0});

  final double size;

  /// Room for a name above the cover.
  final double top;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: top + size,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(left: 16, top: top),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, _) => SkeletonBlock(width: size),
      ),
    );
  }
}

class _Sections extends ConsumerWidget {
  const _Sections(this.catalogue);

  final Catalogue catalogue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = catalogue.albums.mostPlayedFirst.take(6).toList();
    final forYou = ref.watch(forYouProvider);
    final songs = forYou.value ?? const <Song>[];
    final songsHeight = heightWithText(context, 240, 26);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: _sectionsPadding,
      children: [
        SectionTitle(context.l10n.topAlbums),
        const SizedBox(height: 8),
        if (albums.isEmpty)
          EmptyText(context.l10n.noAlbums)
        else
          GridView.builder(
            shrinkWrap: true,
            // The cards have a margin of 4 themselves.
            padding: const EdgeInsets.symmetric(horizontal: 12),
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: _albumGrid,
            itemCount: albums.length,
            itemBuilder: (_, index) => AlbumCard(albums[index]),
          ),
        const SizedBox(height: 20),
        SectionTitle(context.l10n.suggestedCategories),
        const SizedBox(height: 8),
        _Row(
          name: 'categories',
          height: heightWithText(context, 190, 16),
          emptyText: context.l10n.noCategories,
          children: [
            for (final category in catalogue.categories.take(10))
              CategoryCover(category),
          ],
        ),
        const SizedBox(height: 24),
        SectionTitle(context.l10n.forYou),
        const SizedBox(height: 8),
        if (forYou.isLoading && !forYou.hasValue)
          SizedBox(
            height: songsHeight,
            child: const Center(child: CircularProgressIndicator()),
          )
        else
          _Row(
            name: 'songs',
            height: songsHeight,
            emptyText: context.l10n.noSongs,
            children: [
              for (final (index, song) in songs.indexed)
                SongCard(
                  song: song,
                  onTap: () {
                    ref
                        .read(playbackViewModelProvider.notifier)
                        .playSongs(songs, index: index);
                    context.push<void>(Routes.player);
                  },
                ),
            ],
          ),
        const SizedBox(height: 24),
        SectionTitle(context.l10n.artists),
        const SizedBox(height: 8),
        _Row(
          name: 'artists',
          height: heightWithText(context, 210, 15),
          emptyText: context.l10n.noArtists,
          children: [
            for (final artist in catalogue.artists.take(10)) ArtistCard(artist),
          ],
        ),
      ],
    );
  }
}

/// A row that scrolls sideways and remembers where it was.
class _Row extends StatelessWidget {
  const _Row({
    required this.name,
    required this.height,
    required this.emptyText,
    required this.children,
  });

  final String name;
  final double height;
  final String emptyText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return EmptyText(emptyText);
    return SizedBox(
      height: height,
      child: ListView(
        key: PageStorageKey(name),
        scrollDirection: Axis.horizontal,
        // The cards have a gap of 12 behind them.
        padding: const EdgeInsets.only(left: 16, right: 4),
        children: children,
      ),
    );
  }
}
