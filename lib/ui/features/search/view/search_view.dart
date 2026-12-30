import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/catalog_tiles.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/player_deck.dart';
import 'package:mmusic/ui/core/widgets/section_title.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/search/view_model/search_state.dart';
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
              child: found != null
                  // Another search starts at the top again.
                  ? _Results(found, key: ValueKey(found.query))
                  : LoaderView(
                      value: ref.watch(catalogueViewModelProvider),
                      onRetry: () => ref.invalidate(catalogueViewModelProvider),
                      builder: (_, catalogue) => _Browse(catalogue),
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
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      constraints: const BoxConstraints(minHeight: 50),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.text,
        borderRadius: BorderRadius.circular(24),
      ),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        // Otherwise the field takes the focus back, and opens the keyboard,
        // when the user returns from another screen.
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        style: const TextStyle(color: AppColors.background),
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: const Icon(Icons.search, color: AppColors.onLight),
          suffixIcon: ValueListenableBuilder(
            valueListenable: controller,
            builder: (_, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: context.l10n.clearSearch,
                    onPressed: controller.clear,
                    icon: const Icon(Icons.clear, color: AppColors.onLight),
                  ),
          ),
          hintText: context.l10n.searchHint,
          hintStyle: const TextStyle(color: AppColors.onLight, fontSize: 14),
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

/// Songs come last, because more of them are loaded as the list is scrolled.
class _Results extends ConsumerWidget {
  const _Results(this.found, {super.key});

  final SearchState found;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (found.isEmpty && !found.isSaved) {
      return EmptyText(context.l10n.noResults);
    }
    final SearchState(:artists, :albums, :categories, :songs) = found;
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (artists.isNotEmpty)
          _Section(
            title: context.l10n.artists,
            count: artists.length,
            tile: (index) => ArtistTile(artists[index]),
          ),
        if (albums.isNotEmpty)
          _Section(
            title: context.l10n.albums,
            count: albums.length,
            tile: (index) => AlbumTile(albums[index]),
          ),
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
        if (songs.isNotEmpty) _Heading(context.l10n.songs),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.builder(
            // The end is one of the items, so that it is only built, and more
            // is only loaded, when it is scrolled near.
            itemCount: songs.length + 1,
            itemBuilder: (_, index) => index == songs.length
                ? _SongsEnd(found)
                : SongTile(
                    song: songs[index],
                    onTap: () => ref
                        .read(playbackViewModelProvider.notifier)
                        .playSongs(songs, index: index),
                  ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );
  }
}

/// What comes after the last song so far: a spinner while more are loaded, why
/// that failed, or that the songs are those on the device.
class _SongsEnd extends ConsumerWidget {
  const _SongsEnd(this.found);

  final SearchState found;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final search = ref.read(searchViewModelProvider.notifier);
    if (found.error case final error?) {
      return ErrorRetry(error: error, onRetry: search.retry);
    }
    if (found.isLoading || found.next != null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: found.isLoading
              ? const CircularProgressIndicator()
              // The key makes it ask again after a page that did not fill the
              // screen.
              : _OnShown(
                  key: ValueKey(found.next),
                  onShown: search.loadMore,
                  child: const CircularProgressIndicator(),
                ),
        ),
      );
    }
    if (!found.isSaved) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (found.isEmpty) ...[
            Text(context.l10n.noResults, textAlign: TextAlign.center),
            const SizedBox(height: 10),
          ],
          Text(context.l10n.savedCatalogue, textAlign: TextAlign.center),
          TextButton(
            onPressed: search.retry,
            child: Text(
              context.l10n.retry,
              style: const TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Calls [onShown] once, after the frame it is first built in.
class _OnShown extends StatefulWidget {
  const _OnShown({super.key, required this.onShown, required this.child});

  final VoidCallback onShown;
  final Widget child;

  @override
  State<_OnShown> createState() => _OnShownState();
}

class _OnShownState extends State<_OnShown> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onShown();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Shows the first few, so that the sections below are not far away.
class _Section extends StatefulWidget {
  const _Section({
    required this.title,
    required this.count,
    required this.tile,
  });

  static const shownAtFirst = 4;

  final String title;
  final int count;
  final Widget Function(int index) tile;

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  bool _showsAll = false;

  @override
  Widget build(BuildContext context) {
    final isCut = !_showsAll && widget.count > _Section.shownAtFirst;
    return SliverMainAxisGroup(
      slivers: [
        _Heading(widget.title),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.builder(
            itemCount: isCut ? _Section.shownAtFirst : widget.count,
            itemBuilder: (_, index) => widget.tile(index),
          ),
        ),
        if (isCut)
          SliverToBoxAdapter(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TextButton(
                  onPressed: () => setState(() => _showsAll = true),
                  child: Text(
                    context.l10n.showAll(widget.count),
                    style: const TextStyle(color: AppColors.primary),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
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
