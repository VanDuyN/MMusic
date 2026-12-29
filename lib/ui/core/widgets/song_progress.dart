import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';

/// How far the current song is.
class SongProgress extends ConsumerWidget {
  const SongProgress({super.key}) : _isLine = false;

  /// A thin line without a handle or times.
  const SongProgress.line({super.key}) : _isLine = true;

  final bool _isLine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(
      playbackViewModelProvider.select((it) => it.duration),
    );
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
    final progress = position > total ? total : position;
    final seek = ref.read(playbackViewModelProvider.notifier).seek;
    final step = total * 0.05;
    Duration within(Duration time) => time < Duration.zero
        ? Duration.zero
        : time > total
        ? total
        : time;
    String spoken(Duration time) =>
        context.l10n.playbackTime(_clock(within(time)), _clock(total));

    // On its own the bar tells a screen reader a percentage and no name.
    return Semantics(
      container: true,
      slider: true,
      excludeSemantics: true,
      label: context.l10n.playbackPosition,
      value: spoken(progress),
      increasedValue: spoken(progress + step),
      decreasedValue: spoken(progress - step),
      onIncrease: () => seek(within(progress + step)),
      onDecrease: () => seek(within(progress - step)),
      child: _bar(progress, total, seek),
    );
  }

  static String _clock(Duration time) {
    final seconds = time.inSeconds % 60;
    return '${time.inMinutes}:${'$seconds'.padLeft(2, '0')}';
  }

  Widget _bar(
    Duration progress,
    Duration total,
    ValueChanged<Duration> onSeek,
  ) {
    return ProgressBar(
      progress: progress,
      total: total,
      onSeek: onSeek,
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
