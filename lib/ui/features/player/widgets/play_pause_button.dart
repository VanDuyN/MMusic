import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:provider/provider.dart';

/// Shows a spinner instead of an icon while the song is loading.
class PlayPauseButton extends StatelessWidget {
  const PlayPauseButton({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final handler = context.read<SongHandler>();
    return StreamBuilder<PlaybackState>(
      initialData: handler.playbackState.value,
      stream: handler.playbackState,
      builder: (context, snapshot) {
        final state = snapshot.requireData;
        final isWaiting =
            state.playing &&
            (state.processingState == AudioProcessingState.loading ||
                state.processingState == AudioProcessingState.buffering);
        return Container(
          width: size * 1.5,
          height: size * 1.5,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [TColor.primaryTopIcon, TColor.primaryBottomIcon],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            tooltip: state.playing ? 'Tạm dừng' : 'Phát',
            onPressed: state.playing ? handler.pause : handler.play,
            icon: isWaiting
                ? SizedBox.square(
                    dimension: size * 0.8,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: TColor.primaryText,
                    ),
                  )
                : Icon(
                    state.playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_outlined,
                    size: size,
                    color: TColor.primaryText,
                  ),
          ),
        );
      },
    );
  }
}
