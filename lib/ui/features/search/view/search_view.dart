import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/catalog_tiles.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/player_deck.dart';
import 'package:mmusic/ui/core/widgets/section_title.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/search/view_model/search_view_model.dart';

/// Categories to browse until something is typed, then what matches it.
class SearchView extends ConsumerStatefulWidget {
  const SearchView({super.key});

  @override
  ConsumerState<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends ConsumerState<SearchView>
    with AutomaticKeepAliveClientMixin {
  final _query = TextEditingController();

  /// Keeps what was typed when another tab is opened.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _query.addListener(
      () => ref.read(searchViewModelProvider.notifier).search(_query.text),
    );
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final found = ref.watch(searchViewModelProvider);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 5,
        leadingWidth: 70,
        backgroundColor: AppColors.primary30,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Image.asset('assets/img/logo_app.png'),
        ),
        title: Text(
          context.l10n.search,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 27,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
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
            _SearchField(_query),
            Expanded(
              child: LoaderView(
                value: ref.watch(catalogueViewModelProvider),
                onRetry: () => ref.invalidate(catalogueViewModelProvider),
                builder: (_, catalogue) =>
                    found == null ? _Browse(catalogue) : _Results(found),
              ),
            ),
            const PlayerDeck(),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField(this.controller);

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final hintColor = Colors.black.withValues(alpha: 0.28);
    return Container(
      margin: const EdgeInsets.only(top: 30, left: 35, right: 40, bottom: 20),
      height: 50,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.text,
        borderRadius: BorderRadius.circular(24),
      ),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        style: const TextStyle(color: AppColors.background),
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(Icons.search, color: hintColor),
          suffixIcon: ValueListenableBuilder(
            valueListenable: controller,
            builder: (_, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: context.l10n.clearSearch,
                    onPressed: controller.clear,
                    icon: Icon(Icons.clear, color: hintColor),
                  ),
          ),
          hintText: context.l10n.searchHint,
          hintStyle: TextStyle(color: hintColor, fontSize: 13),
        ),
      ),
    );
  }
}

class _Browse extends StatelessWidget {
  const _Browse(this.catalogue);

  final Catalogue catalogue;

  @override
  Widget build(BuildContext context) {
    final categories = catalogue.categories;
    if (categories.isEmpty) return EmptyText(context.l10n.noCategories);
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
        mainAxisExtent: 110,
      ),
      itemCount: categories.length,
      itemBuilder: (_, index) => CategoryCard(categories[index]),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results(this.found);

  final Catalogue found;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:artists, :categories, :albums, :songs) = found;
    if (artists.isEmpty &&
        categories.isEmpty &&
        albums.isEmpty &&
        songs.isEmpty) {
      return EmptyText(context.l10n.noResults);
    }
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (songs.isNotEmpty) ...[
          _Heading(context.l10n.songs),
          _songList(ref, songs),
        ],
        if (artists.isNotEmpty) ...[
          _Heading(context.l10n.artists),
          _list(artists.length, (index) => ArtistTile(artists[index])),
        ],
        if (albums.isNotEmpty) ...[
          _Heading(context.l10n.albums),
          _list(albums.length, (index) => AlbumTile(albums[index])),
        ],
        if (categories.isNotEmpty) ...[
          _Heading(context.l10n.categories),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                mainAxisExtent: 110,
              ),
              itemCount: categories.length,
              itemBuilder: (_, index) => CategoryCard(categories[index]),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );
  }

  Widget _songList(WidgetRef ref, List<Song> songs) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    sliver: SliverList.builder(
      itemCount: songs.length,
      itemBuilder: (context, index) => SongTile(
        song: songs[index],
        onTap: () => ref
            .read(playbackViewModelProvider.notifier)
            .playSongs(songs, index: index),
      ),
    ),
  );

  Widget _list(int count, Widget Function(int index) tile) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    sliver: SliverList.builder(
      itemCount: count,
      itemBuilder: (_, index) => tile(index),
    ),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.only(top: 15),
    sliver: SliverToBoxAdapter(child: SectionTitle(text)),
  );
}
