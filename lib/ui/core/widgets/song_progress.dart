import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';

/// How far the current song is. [total] is zero while it is not known.
class SongProgress extends ConsumerWidget {
  const SongProgress({super.key, required this.total}) : _isLine = false;

  /// A thin line without a handle or times.
  const SongProgress.line({super.key, required this.total}) : _isLine = true;

  final Duration total;
  final bool _isLine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final position = ref.watch(playbackPositionProvider).value ?? Duration.zero;
    if (_isLine) {
      return LinearProgressIndicator(
        minHeight: 2,
        value: total > Duration.zero
            ? (position.inMilliseconds / total.inMilliseconds).clamp(0, 1)
            : 0,
        color: AppColors.primary,
        backgroundColor: AppColors.text28,
      );
    }
    return ProgressBar(
      progress: position > total ? total : position,
      total: total,
      onSeek: ref.read(playbackViewModelProvider.notifier).seek,
      barHeight: 6,
      thumbRadius: 6,
      thumbGlowRadius: 8,
      timeLabelLocation: TimeLabelLocation.below,
      timeLabelPadding: 10,
      thumbColor: AppColors.primary,
      thumbGlowColor: AppColors.primary,
    );
  }
}
