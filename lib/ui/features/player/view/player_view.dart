import 'dart:math' as math;

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/favourite_button.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/motion.dart';
import 'package:mmusic/ui/core/widgets/player_cover.dart';
import 'package:mmusic/ui/core/widgets/song_progress.dart';
import 'package:mmusic/ui/features/player/view_model/lyrics_view_model.dart';
import 'package:mmusic/ui/features/player/widgets/player_controls.dart';
import 'package:mmusic/ui/features/player/widgets/queue_sheet.dart';
import 'package:mmusic/ui/features/player/widgets/sleep_timer_button.dart';
import 'package:mmusic/ui/features/player/widgets/synced_lyrics.dart';

/// The full player. Follows the queue: everything on it belongs to the song
/// that is playing now.
class PlayerView extends ConsumerWidget {
  const PlayerView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playbackViewModelProvider.select((it) => it.song));
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          tooltip: context.l10n.back,
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_sharp, weight: 28),
        ),
        title: Text(
          song == null ? '' : context.l10n.nowPlaying,
          style: const TextStyle(
            color: AppColors.text80,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          const SleepTimerButton(),
          IconButton(
            tooltip: context.l10n.queue,
            onPressed: () => showQueue(context),
            icon: const Icon(Icons.queue_music),
          ),
        ],
      ),
      body: song == null
          ? EmptyText(context.l10n.nothingPlaying)
          // Ends above the phone's own buttons: what is behind them cannot be
          // read, wherever the page is scrolled to.
          : SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _Cover(song),
                    Crossfade(child: _Title(song, key: ValueKey(song.id))),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: SongProgress(),
                    ),
                    const PlayerControls(),
                    _Lyrics(song),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Square, and smaller on a narrow screen.
class _Cover extends StatelessWidget {
  const _Cover(this.song);

  final MediaItem song;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = math.min(constraints.maxWidth, PlayerCover.largeSize);
      return PlayerCover(
        id: song.id,
        image: song.artUri?.toString() ?? '',
        size: size,
        radius: 12,
        canFly: !AppMotion.isOff(context),
      );
    },
  );
}

class _Title extends StatelessWidget {
  const _Title(this.song, {super.key});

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
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            song.artist ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _Lyrics extends ConsumerWidget {
  const _Lyrics(this.song);

  final MediaItem song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSynced = ref.watch(
      syncedLyricsProvider.select((lines) => lines.isNotEmpty),
    );
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 30),
              child: Semantics(
                header: true,
                child: Text(
                  context.l10n.lyrics,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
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
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            // The other lines are dimmed, which can only be read on a dark
            // colour.
            color: isSynced ? AppColors.surface : null,
            gradient: isSynced
                ? null
                : const LinearGradient(
                    colors: [AppColors.primaryStrong, AppColors.primaryDeep],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: isSynced
              ? SyncedLyrics(key: ValueKey(song.id))
              : Text(
                  song.lyrics.trim().isEmpty
                      ? context.l10n.noLyrics
                      : song.lyrics,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
        ),
      ],
    );
  }
}
