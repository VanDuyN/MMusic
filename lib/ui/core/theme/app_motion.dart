import 'package:flutter/widgets.dart';

/// How long things take to change. Nothing repeats, and nothing moves for users
/// who turned animations off.
abstract final class AppMotion {
  /// An icon that is replaced by another one.
  static const swap = Duration(milliseconds: 120);

  /// The heart, when a song has become a favourite.
  static const pop = Duration(milliseconds: 140);

  /// The colour of the line being sung.
  static const highlight = Duration(milliseconds: 150);

  /// Data in the place of its skeleton.
  static const appear = Duration(milliseconds: 160);

  /// The gap that a removed row leaves.
  static const collapse = Duration(milliseconds: 240);

  /// Slow at first as well: with [curve] nearly all of the gap is closed before
  /// the eye has found it.
  static const collapseCurve = Curves.easeInOut;

  /// The next song in the place of the previous one.
  static const crossfade = Duration(milliseconds: 200);

  /// The deck, when the first song is played.
  static const slide = Duration(milliseconds: 220);

  /// How long nothing is shown while loading, so that quick answers do not
  /// flash a skeleton.
  static const patience = Duration(milliseconds: 200);

  static const curve = Curves.easeOutCubic;

  static bool isOff(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}
