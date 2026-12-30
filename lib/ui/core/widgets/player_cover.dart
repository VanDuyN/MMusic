import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/motion.dart';

/// The square cover of a song, in the player and in what opens it. Flies
/// between the two when both have [canFly].
class PlayerCover extends StatefulWidget {
  const PlayerCover({
    super.key,
    required this.id,
    required this.image,
    required this.size,
    required this.radius,
    required this.canFly,
  });

  /// Of the song.
  final String id;
  final String image;
  final double size;
  final double radius;
  final bool canFly;

  /// On the deck.
  static const smallSize = 56.0;

  /// On a card.
  static const cardSize = 182.0;

  /// In the player, where the screen is wide enough.
  static const largeSize = 330.0;

  static const tag = 'player-cover';

  /// The same on every screen in the player, so that the image can be decoded
  /// before its size there is known.
  double get _decodeWidth => size > cardSize ? largeSize : size;

  @override
  State<PlayerCover> createState() => _PlayerCoverState();
}

class _PlayerCoverState extends State<PlayerCover> {
  /// Keeps the image while the [Hero] around it comes and goes.
  final _image = GlobalKey();

  static Widget _inFlight(
    BuildContext context,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext from,
    BuildContext to,
  ) {
    PlayerCover coverOf(BuildContext hero) =>
        hero.findAncestorWidgetOfExactType<PlayerCover>()!;
    final isOpening = direction == HeroFlightDirection.push;
    return _InFlight(coverOf(isOpening ? from : to));
  }

  @override
  Widget build(BuildContext context) {
    final PlayerCover(:id, :image, :size, :radius) = widget;
    final cover = ClipRRect(
      key: _image,
      borderRadius: BorderRadius.circular(radius),
      child: Crossfade(
        child: Artwork(
          image,
          key: ValueKey(id),
          width: size,
          height: size,
          decodeWidth: widget._decodeWidth,
          whileLoading: size > PlayerCover.cardSize
              ? _Smaller(image, size: size)
              : null,
        ),
      ),
    );
    // Not one that is turned off: the deck around this may be a Hero itself.
    if (!widget.canFly) return cover;
    return Hero(
      tag: PlayerCover.tag,
      flightShuttleBuilder: _inFlight,
      child: cover,
    );
  }
}

/// Until the large cover is there: the one of a card or of the deck, which
/// has often been shown already, or else a plain square.
class _Smaller extends StatelessWidget {
  const _Smaller(this.image, {required this.size});

  final String image;
  final double size;

  @override
  Widget build(BuildContext context) => Artwork(
    image,
    width: size,
    height: size,
    decodeWidth: PlayerCover.cardSize,
    whileLoading: Artwork(
      image,
      width: size,
      height: size,
      decodeWidth: PlayerCover.smallSize,
      whileLoading: SizedBox.square(
        dimension: size,
        child: const ColoredBox(color: AppColors.skeleton),
      ),
    ),
  );
}

/// Fills whatever size it has on its way.
class _InFlight extends StatelessWidget {
  const _InFlight(this.small);

  /// What the player is opened from. The player can still have the song from
  /// before.
  final PlayerCover small;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.skeleton),
        // Already decoded, for until the large one is.
        Artwork(small.image, decodeWidth: small._decodeWidth),
        Artwork(small.image, decodeWidth: PlayerCover.largeSize),
      ],
    ),
  );
}
