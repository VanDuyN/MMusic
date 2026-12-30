import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/core/widgets/motion.dart';
import 'package:mmusic/ui/core/widgets/play_pause_button.dart';
import 'package:mmusic/ui/core/widgets/player_cover.dart';
import 'package:mmusic/ui/core/widgets/song_progress.dart';

/// The current song at the bottom of a screen. Takes no room when nothing has
/// been played; a tap opens the full player.
class PlayerDeck extends ConsumerStatefulWidget {
  const PlayerDeck({super.key, this.isShared = false});

  /// Whether this is the one deck of its screen. The user then sees a single
  /// deck go from its place on one screen to that on the next, instead of two
  /// that fade through each other.
  final bool isShared;

  static const tag = 'player-deck';

  @override
  ConsumerState<PlayerDeck> createState() => _PlayerDeckState();
}

class _PlayerDeckState extends ConsumerState<PlayerDeck>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: AppMotion.slide,
    value: 1,
  );
  late final _position = Tween(
    begin: const Offset(0, 1),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.curve));

  /// From opening the player here until it is closed. Several screens have a
  /// deck: only the cover of this one may fly to the player and back.
  bool _isOpen = false;
  Animation<double>? _covering;

  /// Keeps what is inside while the [Hero] around it comes and goes.
  final _inside = GlobalKey();

  Future<void> _open() async {
    if (AppMotion.isOff(context)) {
      await context.push<void>(Routes.player);
      return;
    }
    setState(() => _isOpen = true);
    await context.push<void>(Routes.player);
    if (!mounted) return;
    // The player has only started to leave.
    final covering = ModalRoute.of(context)?.secondaryAnimation;
    if (covering == null || covering.isDismissed) {
      setState(() => _isOpen = false);
      return;
    }
    _covering?.removeStatusListener(_onCovering);
    _covering = covering..addStatusListener(_onCovering);
  }

  void _onCovering(AnimationStatus status) {
    if (!status.isDismissed) return;
    _covering?.removeStatusListener(_onCovering);
    _covering = null;
    setState(() => _isOpen = false);
  }

  @override
  void dispose() {
    _covering?.removeStatusListener(_onCovering);
    _controller.dispose();
    super.dispose();
  }

  /// Comes up with the first song, on the screen the user is looking at.
  void _onSong(MediaItem? previous, MediaItem? song) {
    if (previous != null || song == null || AppMotion.isOff(context)) return;
    if (ModalRoute.of(context)?.isCurrent ?? true) _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<MediaItem?>(
      playbackViewModelProvider.select((it) => it.song),
      _onSong,
    );
    final song = ref.watch(playbackViewModelProvider.select((it) => it.song));
    if (song == null) return const SizedBox.shrink();
    final deck = ClipRect(
      key: _inside,
      child: SlideTransition(
        position: _position,
        child: _Deck(song, onTap: _open, coverCanFly: _isOpen),
      ),
    );
    // On the way to the player only the cover flies, and a Hero cannot be in
    // another.
    if (!widget.isShared || _isOpen || AppMotion.isOff(context)) return deck;
    return Hero(
      tag: PlayerDeck.tag,
      // Going back by a swipe too.
      transitionOnUserGestures: true,
      flightShuttleBuilder: (_, _, _, _, _) => const _InFlight(),
      child: deck,
    );
  }
}

/// Between two screens.
class _InFlight extends ConsumerWidget {
  const _InFlight();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playbackViewModelProvider.select((it) => it.song));
    return song == null ? const SizedBox.shrink() : _Deck(song);
  }
}

class _Deck extends StatelessWidget {
  const _Deck(this.song, {this.onTap, this.coverCanFly = false});

  final MediaItem song;
  final VoidCallback? onTap;
  final bool coverCanFly;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          // Grows with the size of the phone's text.
          minTileHeight: 78,
          onTap: onTap,
          leading: PlayerCover(
            song,
            size: PlayerCover.smallSize,
            radius: 8,
            canFly: coverCanFly,
          ),
          title: Crossfade(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              song.title,
              key: ValueKey(song.id),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          subtitle: song.artist == null
              ? null
              : Crossfade(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    song.artist!,
                    key: ValueKey(song.id),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
          trailing: const PlayPauseButton(size: 32),
        ),
        const SongProgress.line(),
      ],
    ),
  );
}
