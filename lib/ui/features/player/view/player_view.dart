import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/favourite_button.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/features/player/widgets/player_controls.dart';
import 'package:mmusic/ui/features/player/widgets/song_progress.dart';
import 'package:provider/provider.dart';

/// The full player. Follows the queue: everything on it belongs to the song
/// that is playing now.
class PlayerView extends StatelessWidget {
  const PlayerView({super.key});

  @override
  Widget build(BuildContext context) {
    final handler = context.read<SongHandler>();
    return StreamBuilder<MediaItem?>(
      initialData: handler.mediaItem.value,
      stream: handler.mediaItem,
      builder: (context, snapshot) {
        final song = snapshot.data;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: TColor.bg,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              tooltip: 'Quay lại',
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_sharp, weight: 28),
            ),
            title: Text(
              song?.title ?? '',
              style: TextStyle(
                color: TColor.primaryText80,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: song == null
              ? const EmptyText('Chưa có bài hát nào đang phát')
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Artwork(
                        song.artUri?.toString() ?? '',
                        width: 330,
                        height: 345,
                        fit: BoxFit.contain,
                      ),
                      _Title(song),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: SongProgress(
                          total: song.duration ?? Duration.zero,
                        ),
                      ),
                      const PlayerControls(),
                      _Lyrics(song),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.song);

  final MediaItem song;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 20, top: 20, right: 10, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: TColor.primaryText,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            song.artist ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: TColor.primaryText60,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Lyrics extends StatelessWidget {
  const _Lyrics(this.song);

  final MediaItem song;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 30),
              child: Text(
                'Lời',
                style: TextStyle(
                  color: TColor.primaryText60,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: FavouriteButton(songId: song.id),
            ),
          ],
        ),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.all(10),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [TColor.primaryBottomIcon, TColor.primary],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            song.lyrics.trim().isEmpty
                ? 'Bài hát này chưa có lời'
                : song.lyrics,
            style: TextStyle(
              color: TColor.primaryText,
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
        ),
      ],
    );
  }
}
