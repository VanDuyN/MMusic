import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mmusic/components/player_button.dart';
import 'package:mmusic/components/song_progress.dart';
import 'package:mmusic/services/song_handler.dart';
import 'package:mmusic/common/color_extension.dart';
import 'package:mmusic/ui/core/favourite_button.dart';

class MainPlayerView extends StatefulWidget {
  final bool isLast;
  final SongHandler songHandler;
  final String name;

  const MainPlayerView({
    super.key,
    required this.songHandler,
    required this.isLast,
    required this.name,
  });

  @override
  _MainPlayerViewState createState() => _MainPlayerViewState();
}

class _MainPlayerViewState extends State<MainPlayerView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: TColor.bg,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(Icons.arrow_back_sharp, weight: 28),
        ),
        title: Center(
          child: Text(
            widget.name,
            style: TextStyle(
              color: TColor.primaryText80,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 5),
            child: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.more_vert, weight: 24),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: StreamBuilder<MediaItem?>(
          stream: widget.songHandler.mediaItem.stream,
          builder: (context, snapshot) {
            MediaItem? playingSong = snapshot.data;
            if (playingSong == null) {
              return const SizedBox.shrink();
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  if (!widget.isLast) _buildArtwork(playingSong),
                  _buildContent(context, playingSong),
                  _buildLyrics(context, playingSong),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLyrics(BuildContext context, MediaItem playingSong) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 30),
              child: Text(
                "Lời",
                style: TextStyle(
                  color: TColor.primaryText60,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: FavouriteButton(
                songId: playingSong.displayDescription ?? '',
              ),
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
            playingSong.displaySubtitle.toString(),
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

  Widget _buildArtwork(MediaItem playingSong) {
    return Image.network(
      playingSong.artUri.toString(),
      height: 345,
      width: 330,
      fit: BoxFit.contain,
    );
  }

  Widget _buildContent(BuildContext context, MediaItem playingSong) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildTitle(context, playingSong),
        _buildProgress(playingSong.duration!),
        _buildTrailingWidget(context, playingSong),
      ],
    );
  }

  Widget _buildTitle(BuildContext context, MediaItem playingSong) {
    return Container(
      padding: const EdgeInsets.only(left: 20, top: 20, right: 10, bottom: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isLast ? "" : playingSong.title,
            maxLines: 1,
            style: TextStyle(
              color: TColor.primaryText,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            widget.isLast ? "" : playingSong.artist!,
            maxLines: 1,
            style: TextStyle(
              color: TColor.primaryText60,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTrailingWidget(BuildContext context, MediaItem playingSong) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [PlayerButton(songHandler: widget.songHandler)],
    );
  }

  Widget _buildProgress(Duration totalDuration) {
    return ListTile(
      title: widget.isLast
          ? null
          : SongProgress(
              totalDuration: totalDuration,
              songHandler: widget.songHandler,
              isPlayDeck: true,
            ),
    );
  }
}
