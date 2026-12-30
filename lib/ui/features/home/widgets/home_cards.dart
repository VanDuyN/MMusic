import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/models/album.dart';
import 'package:mmusic/data/models/artist.dart';
import 'package:mmusic/data/models/music_category.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/cover_color.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/player_cover.dart';
import 'package:mmusic/ui/core/widgets/player_opener.dart';

/// What [height] has to be when the phone's text size is larger than normal, for
/// a card whose lines of text have [fontSize] in total.
double heightWithText(BuildContext context, double height, double fontSize) {
  final growth = MediaQuery.textScalerOf(context).scale(fontSize) - fontSize;
  const lineHeight = 1.4;
  return growth <= 0 ? height : height + growth * lineHeight;
}

class AlbumCard extends StatelessWidget {
  const AlbumCard(this.album, {super.key});

  final Album album;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.hardEdge,
        child: InkWell(
          onTap: () => context.push<void>(Routes.album(album.id)),
          child: Row(
            children: [
              Artwork(album.image, width: 68, height: 68),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, right: 5),
                  child: Text(
                    album.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryCover extends StatelessWidget {
  const CategoryCover(this.category, {super.key});

  final MusicCategory category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push<void>(Routes.category(category.id)),
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 150,
              height: heightWithText(context, 30, 16),
              child: Text(
                category.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.text80,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              color: coverColor(category.id),
              padding: const EdgeInsets.only(bottom: 6.5),
              child: Artwork(category.image, width: 150, height: 150),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the player, which its cover flies to.
class SongCard extends ConsumerStatefulWidget {
  const SongCard({super.key, required this.song, required this.play});

  final Song song;
  final VoidCallback play;

  @override
  ConsumerState<SongCard> createState() => _SongCardState();
}

class _SongCardState extends ConsumerState<SongCard> with PlayerOpener {
  /// Whether the player has had this song since it was opened here.
  bool _hasPlayed = false;

  void _open() {
    _hasPlayed = false;
    widget.play();
    openPlayer();
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;
    final isCurrent = ref.watch(
      playbackViewModelProvider.select((it) => it.song?.id == song.id),
    );
    _hasPlayed |= isCurrent;
    return Container(
      width: PlayerCover.cardSize,
      margin: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: _open,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PlayerCover(
              id: song.id,
              image: song.image,
              size: PlayerCover.cardSize,
              radius: 8,
              // Not back from the cover of another song.
              canFly: isOpen && (isCurrent || !_hasPlayed),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                song.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                song.artistName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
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

class ArtistCard extends StatelessWidget {
  const ArtistCard(this.artist, {super.key});

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: () => context.push<void>(Routes.artist(artist.id)),
        child: Column(
          children: [
            ClipOval(child: Artwork(artist.image, width: 160, height: 160)),
            Container(
              width: 160,
              margin: const EdgeInsets.only(top: 10),
              child: Text(
                artist.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 15,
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
