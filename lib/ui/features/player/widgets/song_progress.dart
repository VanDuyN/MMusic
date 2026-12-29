import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:provider/provider.dart';

/// How far the current song is. [total] is zero while it is not known.
class SongProgress extends StatelessWidget {
  const SongProgress({super.key, required this.total}) : _isLine = false;

  /// A thin line without a handle or times.
  const SongProgress.line({super.key, required this.total}) : _isLine = true;

  final Duration total;
  final bool _isLine;

  @override
  Widget build(BuildContext context) {
    final handler = context.read<SongHandler>();
    return StreamBuilder<Duration>(
      stream: handler.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        if (_isLine) {
          return LinearProgressIndicator(
            minHeight: 2,
            value: total > Duration.zero
                ? (position.inMilliseconds / total.inMilliseconds).clamp(0, 1)
                : 0,
            color: TColor.primary,
            backgroundColor: TColor.primaryText28,
          );
        }
        return ProgressBar(
          progress: position > total ? total : position,
          total: total,
          onSeek: handler.seek,
          barHeight: 6,
          thumbRadius: 6,
          thumbGlowRadius: 8,
          timeLabelLocation: TimeLabelLocation.below,
          timeLabelPadding: 10,
          thumbColor: TColor.primary,
          thumbGlowColor: TColor.primary,
        );
      },
    );
  }
}
