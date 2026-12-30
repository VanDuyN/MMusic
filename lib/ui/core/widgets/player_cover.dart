import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/motion.dart';

/// The square cover of the current song, on the deck and in the player. Flies
/// between the two when both have [canFly].
class PlayerCover extends StatefulWidget {
  const PlayerCover(
    this.song, {
    super.key,
    required this.size,
    required this.radius,
    required this.canFly,
  });

  final MediaItem song;
  final double size;
  final double radius;
  final bool canFly;

  /// On the deck.
  static const smallSize = 56.0;

  /// In the player, where the screen is wide enough.
  static const largeSize = 330.0;

  static const tag = 'player-cover';

  @override
  State<PlayerCover> createState() => _PlayerCoverState();
}

class _PlayerCoverState extends State<PlayerCover> {
  /// Keeps the image while the [Hero] around it comes and goes.
  final _image = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final PlayerCover(:song, :size, :radius) = widget;
    final image = song.artUri?.toString() ?? '';
    final cover = ClipRRect(
      key: _image,
      borderRadius: BorderRadius.circular(radius),
      child: Crossfade(
        child: Artwork(
          image,
          key: ValueKey(song.id),
          width: size,
          height: size,
          decodeWidth: size > PlayerCover.smallSize
              ? PlayerCover.largeSize
              : null,
        ),
      ),
    );
    // Not one that is turned off: the deck around this may be a Hero itself.
    if (!widget.canFly) return cover;
    return Hero(
      tag: PlayerCover.tag,
      flightShuttleBuilder: (_, _, _, _, _) => _InFlight(image),
      child: cover,
    );
  }
}

/// Fills whatever size it has on its way.
class _InFlight extends StatelessWidget {
  const _InFlight(this.image);

  final String image;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Stack(
      fit: StackFit.expand,
      children: [
        // Already decoded by the deck, for until the large one is.
        Artwork(image, decodeWidth: PlayerCover.smallSize),
        Artwork(image, decodeWidth: PlayerCover.largeSize),
      ],
    ),
  );
}
