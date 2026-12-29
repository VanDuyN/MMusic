import 'package:flutter/material.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/async_loader.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/core/widgets/section_title.dart';
import 'package:mmusic/ui/features/home/widgets/home_cards.dart';
import 'package:mmusic/ui/features/notifications/view/notification_view.dart';
import 'package:mmusic/ui/features/player/view/player_view.dart';
import 'package:mmusic/ui/features/player/widgets/player_deck.dart';
import 'package:mmusic/ui/features/settings/view/settings_view.dart';
import 'package:mmusic/ui/features/shell/widgets/app_drawer.dart';
import 'package:provider/provider.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final _catalogue = AsyncLoader(context.read<CatalogRepository>().all);

  @override
  void dispose() {
    _catalogue.dispose();
    super.dispose();
  }

  Future<void> _refresh() {
    context.read<CatalogRepository>().invalidate();
    return refreshWithNotice(context, _catalogue);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: _appBar(context),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [TColor.primary30, Colors.transparent, Colors.transparent],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: LoaderView(
                loader: _catalogue,
                builder: (_, catalogue) => RefreshIndicator(
                  onRefresh: _refresh,
                  child: _Sections(catalogue),
                ),
              ),
            ),
            const PlayerDeck(),
          ],
        ),
      ),
    );
  }

  AppBar _appBar(BuildContext context) {
    return AppBar(
      titleSpacing: 0,
      leadingWidth: 70,
      backgroundColor: TColor.primary30,
      elevation: 0,
      leading: const _ProfileButton(),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chào mừng quay trở lại !!!',
            style: TextStyle(
              color: TColor.primaryText,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            'mmusic',
            style: TextStyle(
              color: TColor.primaryText60,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Thông báo',
          onPressed: () => openPage(context, const NotificationView()),
          icon: Image.asset('assets/img/bell_tab.png', width: 25, height: 25),
        ),
        IconButton(
          tooltip: 'Cài đặt',
          onPressed: () => openPage(context, const SettingsView()),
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
class _ProfileButton extends StatelessWidget {
  const _ProfileButton();

  @override
  Widget build(BuildContext context) {
    final image = context.select<AuthRepository, String>(
      (auth) => auth.user?.image ?? '',
    );
    return IconButton(
      tooltip: 'Mở menu',
      onPressed: () => Scaffold.of(context).openDrawer(),
      icon: CircleAvatar(
        radius: 49,
        backgroundColor: TColor.primary,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: ClipOval(child: Artwork(image, width: 35, height: 35)),
        ),
      ),
    );
  }
}

class _Sections extends StatelessWidget {
  const _Sections(this.catalogue);

  final Catalogue catalogue;

  @override
  Widget build(BuildContext context) {
    final albums = catalogue.albums.take(6).toList();
    final songs = catalogue.songs.take(20).toList();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 25),
      children: [
        const SectionTitle('Album nghe nhiều'),
        const SizedBox(height: 5),
        if (albums.isEmpty)
          const EmptyText('Chưa có album nào')
        else
          GridView.builder(
            shrinkWrap: true,
            padding: const EdgeInsets.only(left: 15, right: 5),
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 3,
              mainAxisSpacing: 3,
              mainAxisExtent: 83,
            ),
            itemCount: albums.length,
            itemBuilder: (_, index) => AlbumCard(albums[index]),
          ),
        const SizedBox(height: 20),
        const SectionTitle('Thể loại đề xuất'),
        _Row(
          name: 'categories',
          height: 200,
          emptyText: 'Chưa có thể loại nào',
          children: [
            for (final category in catalogue.categories.take(10))
              CategoryCover(category),
          ],
        ),
        const SizedBox(height: 20),
        const SectionTitle('Dành cho bạn'),
        const SizedBox(height: 10),
        _Row(
          name: 'songs',
          height: 250,
          emptyText: 'Chưa có bài hát nào',
          children: [
            for (final (index, song) in songs.indexed)
              SongCard(
                song: song,
                onTap: () {
                  context.read<SongHandler>().playSongs(songs, index: index);
                  openPage(context, const PlayerView());
                },
              ),
          ],
        ),
        const SectionTitle('Nghệ sĩ'),
        const SizedBox(height: 10),
        _Row(
          name: 'artists',
          height: 210,
          padding: const EdgeInsets.only(left: 20),
          emptyText: 'Chưa có nghệ sĩ nào',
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
    this.padding = EdgeInsets.zero,
  });

  final String name;
  final double height;
  final String emptyText;
  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return EmptyText(emptyText);
    return SizedBox(
      height: height,
      child: ListView(
        key: PageStorageKey(name),
        scrollDirection: Axis.horizontal,
        padding: padding,
        children: children,
      ),
    );
  }
}
