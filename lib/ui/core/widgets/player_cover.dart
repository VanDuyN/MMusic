import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/motion.dart';

/// The square cover of the current song, on the deck and in the player. Flies
/// between the two when both have [canFly].
class PlayerCover extends StatelessWidget {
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

  @override
  Widget build(BuildContext context) {
    final image = song.artUri?.toString() ?? '';
    return HeroMode(
      enabled: canFly,
      child: Hero(
        tag: 'player-cover',
        flightShuttleBuilder: (_, _, _, _, _) => _InFlight(image),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Crossfade(
            child: Artwork(
              image,
              key: ValueKey(song.id),
              width: size,
              height: size,
              decodeWidth: size > smallSize ? largeSize : null,
            ),
          ),
        ),
      ),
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
