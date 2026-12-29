import 'package:flutter/material.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/ui/core/view_models/async_loader.dart';
import 'package:mmusic/ui/core/widgets/favourite_button.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/features/songs/widgets/song_tile.dart';
import 'package:provider/provider.dart';

/// The songs the user has marked, newest first.
class FavouriteSongsView extends StatefulWidget {
  const FavouriteSongsView({super.key});

  @override
  State<FavouriteSongsView> createState() => _FavouriteSongsViewState();
}

class _FavouriteSongsViewState extends State<FavouriteSongsView> {
  late final _catalogue = AsyncLoader(
    () => context.read<CatalogRepository>().songs(),
  );

  @override
  void dispose() {
    _catalogue.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(title: 'Bài hát yêu thích', body: _body(context));
  }

  Widget _body(BuildContext context) {
    if (!context.watch<AuthRepository>().isLoggedIn) {
      return const EmptyText('Đăng nhập để xem bài hát yêu thích');
    }
    final favourites = context.watch<FavouritesRepository>();
    if (favourites.error != null && favourites.ids.isEmpty) {
      return ErrorRetry(error: favourites.error, onRetry: favourites.load);
    }
    if (favourites.isLoading && favourites.ids.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (favourites.ids.isEmpty) {
      return const EmptyText('Không có bài hát yêu thích nào');
    }
    return LoaderView(
      loader: _catalogue,
      builder: (context, all) {
        final byId = {for (final song in all) song.id: song};
        final songs = [for (final id in favourites.ids) ?byId[id]];
        return RefreshIndicator(
          onRefresh: favourites.load,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(28, 0, 8, 30),
            itemCount: songs.length,
            itemBuilder: (context, index) => Row(
              children: [
                Expanded(
                  child: SongTile(
                    song: songs[index],
                    onTap: () => context.read<SongHandler>().playSongs(
                      songs,
                      index: index,
                    ),
                  ),
                ),
                FavouriteButton(songId: songs[index].id, size: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}
