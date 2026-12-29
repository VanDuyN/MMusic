import 'package:flutter/material.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/async_loader.dart';
import 'package:mmusic/ui/core/widgets/catalog_tiles.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/features/player/widgets/player_deck.dart';
import 'package:mmusic/ui/features/songs/view/favourite_songs_view.dart';
import 'package:mmusic/ui/features/songs/widgets/song_tile.dart';
import 'package:provider/provider.dart';

class LibraryView extends StatefulWidget {
  const LibraryView({super.key});

  @override
  State<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends State<LibraryView> {
  late final _catalogue = AsyncLoader(context.read<CatalogRepository>().all);

  @override
  void dispose() {
    _catalogue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            'Thư viện của bạn',
            style: TextStyle(
              color: TColor.primaryTextM,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tabBar(),
            Expanded(
              child: TabBarView(
                children: [
                  _MyLibrary(_catalogue),
                  LoaderView(
                    loader: _catalogue,
                    builder: (_, all) => ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      itemCount: all.artists.length,
                      itemBuilder: (_, index) => ArtistTile(all.artists[index]),
                    ),
                  ),
                  LoaderView(
                    loader: _catalogue,
                    builder: (_, all) => ListView.builder(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 15),
                      itemCount: all.albums.length,
                      itemBuilder: (_, index) => AlbumTile(all.albums[index]),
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

  Widget _tabBar() {
    const style = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
    return SizedBox(
      height: kToolbarHeight,
      child: TabBar(
        isScrollable: true,
        indicatorPadding: const EdgeInsets.all(5),
        labelColor: TColor.primary,
        labelStyle: style,
        unselectedLabelColor: TColor.primaryText,
        unselectedLabelStyle: style,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: TColor.primary, width: 2),
        ),
        tabs: const [
          Tab(text: 'Thư viện'),
          Tab(text: 'Nghệ sĩ'),
          Tab(text: 'Albums'),
        ],
      ),
    );
  }
}

/// Favourites and what was played recently.
class _MyLibrary extends StatelessWidget {
  const _MyLibrary(this.catalogue);

  final AsyncLoader<Catalogue> catalogue;

  @override
  Widget build(BuildContext context) {
    final recentIds = context.watch<HistoryRepository>().ids;
    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 20),
      children: [
        LibraryAction(
          icon: Icons.favorite_border,
          label: 'Bài hát bạn yêu thích',
          onTap: () => openPage(context, const FavouriteSongsView()),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Image.asset('assets/img/sort.png', width: 17, height: 13),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Danh sách nghe gần đây',
                style: TextStyle(
                  color: TColor.primaryTextTitleColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        LoaderView(
          loader: catalogue,
          builder: (context, all) {
            final byId = {for (final song in all.songs) song.id: song};
            final songs = [for (final id in recentIds) ?byId[id]];
            if (songs.isEmpty) {
              return const EmptyText('Bài hát bạn nghe sẽ hiện ở đây');
            }
            return Column(
              children: [
                for (final (index, song) in songs.indexed)
                  SongTile(
                    song: song,
                    onTap: () => context.read<SongHandler>().playSongs(
                      songs,
                      index: index,
                    ),
                  ),
              ],
            );
          },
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
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [TColor.primaryTopIcon, TColor.primaryBottomIcon],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Icon(icon, size: 24, color: TColor.bg),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: TColor.primaryText,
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
