import 'package:flutter/material.dart';
import 'package:mmusic/config/app_config.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';

/// A picture from the backend, or the app logo while there is none.
class Artwork extends StatelessWidget {
  const Artwork(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.decodeWidth,
  });

  /// Path or URL as sent by the API; may be empty.
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  /// Logical width to decode at when [width] is unset or unbounded.
  final double? decodeWidth;

  @override
  Widget build(BuildContext context) {
    final url = AppConfig.mediaUrl(path);
    if (url == null) return _placeholder();

    // Covers are larger than most places they appear in: decoding them at the
    // size on screen keeps long lists light on memory.
    final shownWidth = decodeWidth ?? width;
    final cacheWidth = shownWidth != null && shownWidth.isFinite
        ? (shownWidth * MediaQuery.devicePixelRatioOf(context)).round()
        : null;
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  Widget _placeholder() => Image.asset(
    'assets/img/logo_app.png',
    width: width,
    height: height,
    fit: fit,
    color: TColor.primaryText,
  );
}
