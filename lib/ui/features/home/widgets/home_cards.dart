import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/data/models/album.dart';
import 'package:mmusic/data/models/artist.dart';
import 'package:mmusic/data/models/music_category.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';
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
  /// From a tap until the player is on its way.
  bool _isOpening = false;

  Future<void> _open() async {
    if (_isOpening) return;
    _isOpening = true;
    widget.play();
    // Changing the song keeps the phone busy for some frames. The cover would
    // skip them, which is most of its way.
    if (!_isCurrent && !AppMotion.isOff(context)) {
      await _becomesCurrent();
    }
    // The user may have gone elsewhere.
    if (mounted && ModalRoute.of(context)?.isCurrent != false) {
      unawaited(openPlayer());
      await WidgetsBinding.instance.endOfFrame;
    }
    _isOpening = false;
  }

  /// Until the player covers this screen.
  bool get _isUncovered =>
      switch (ModalRoute.of(context)?.secondaryAnimation?.status) {
        AnimationStatus.dismissed || AnimationStatus.forward => true,
        _ => false,
      };

  bool get _isCurrent =>
      ref.read(playbackViewModelProvider).song?.id == widget.song.id;

  /// No longer than a tap may go without an answer: the song can fail.
  Future<void> _becomesCurrent() async {
    final isCurrent = Completer<void>();
    final subscription = ref.listenManual(
      playbackViewModelProvider.select((it) => it.song?.id),
      (_, id) {
        if (id == widget.song.id && !isCurrent.isCompleted) {
          isCurrent.complete();
        }
      },
    );
    await isCurrent.future.timeout(AppMotion.patience, onTimeout: () {});
    subscription.close();
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;
    final isCurrent = ref.watch(
      playbackViewModelProvider.select((it) => it.song?.id == song.id),
    );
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
              // Always there, whatever the player says while it changes the
              // song, but not back from the cover of another song.
              canFly: isOpen && (isCurrent || _isUncovered),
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
