import 'package:flutter/material.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/models/album.dart';
import 'package:mmusic/data/models/artist.dart';
import 'package:mmusic/data/models/music_category.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/async_loader.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/features/songs/widgets/song_tile.dart';
import 'package:provider/provider.dart';

/// The songs of an album, an artist or a category, below its cover.
class SongListView extends StatefulWidget {
  const SongListView._({
    required this.title,
    required this.heading,
    required this.description,
    required this.image,
    required this.fetch,
    this.showArtist = true,
  });

  factory SongListView.album(Album album) => SongListView._(
    title: 'Album',
    heading: album.name,
    description: album.title,
    image: album.image,
    fetch: (catalog) => catalog.songsByIds(album.songIds),
  );

  factory SongListView.artist(Artist artist) => SongListView._(
    title: 'Nghệ sĩ',
    heading: artist.name,
    description: artist.title,
    image: artist.image,
    fetch: (catalog) => catalog.songsByArtist(artist.id),
    showArtist: false,
  );

  factory SongListView.category(MusicCategory category) => SongListView._(
    title: 'Thể loại',
    heading: category.name,
    description: category.title,
    image: category.image,
    fetch: (catalog) => catalog.songsByCategory(category.id),
  );

  final String title;
  final String heading;
  final String description;
  final String image;
  final Future<List<Song>> Function(CatalogRepository catalog) fetch;
  final bool showArtist;

  @override
  State<SongListView> createState() => _SongListViewState();
}

class _SongListViewState extends State<SongListView> {
  late final _songs = AsyncLoader(
    () => widget.fetch(context.read<CatalogRepository>()),
  );

  @override
  void dispose() {
    _songs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: widget.title,
      body: RefreshIndicator(
        onRefresh: () => refreshWithNotice(context, _songs),
        child: ListenableBuilder(
          listenable: _songs,
          builder: (context, _) {
            final songs = _songs.data ?? const <Song>[];
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 0),
                  sliver: SliverToBoxAdapter(child: _Header(widget)),
                ),
                if (songs.isEmpty)
                  SliverToBoxAdapter(
                    child: LoaderView(
                      loader: _songs,
                      emptyText: 'Chưa có bài hát nào',
                      builder: (_, _) => const SizedBox.shrink(),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(28, 0, 28, 30),
                    sliver: SliverList.builder(
                      itemCount: songs.length,
                      itemBuilder: (context, index) => SongTile(
                        song: songs[index],
                        showArtist: widget.showArtist,
                        onTap: () => context.read<SongHandler>().playSongs(
                          songs,
                          index: index,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.view);

  final SongListView view;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Artwork(
          view.image,
          width: double.maxFinite,
          height: 320,
          decodeWidth: MediaQuery.sizeOf(context).width,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            view.heading,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: TColor.primaryText,
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        if (view.description.isNotEmpty)
          Text(
            view.description,
            style: TextStyle(
              color: TColor.primaryText60,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}
