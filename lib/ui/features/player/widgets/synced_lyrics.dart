import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/features/player/view_model/lyrics_view_model.dart';

/// Lyrics that follow the music: the line being sung stands out and stays in
/// the middle, and tapping a line plays from there.
class SyncedLyrics extends ConsumerStatefulWidget {
  const SyncedLyrics({super.key});

  @override
  ConsumerState<SyncedLyrics> createState() => _SyncedLyricsState();
}

class _SyncedLyricsState extends ConsumerState<SyncedLyrics> {
  /// How long the lines stay where the user scrolled them.
  static const _pause = Duration(seconds: 4);

  final _scroll = ScrollController();

  /// By line. Each keeps its own, so that its colour can change gradually.
  final _keys = <int, GlobalKey>{};
  Timer? _paused;

  @override
  void initState() {
    super.initState();
    _followAfterBuild();
  }

  @override
  void dispose() {
    _paused?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _followAfterBuild() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _follow());

  void _follow() {
    if (!mounted || _paused != null || !_scroll.hasClients) return;
    final line = _keys[ref.read(currentLyricLineProvider)]?.currentContext
        ?.findRenderObject();
    final still = MediaQuery.disableAnimationsOf(context);
    final duration = still ? Duration.zero : const Duration(milliseconds: 300);
    if (line == null) {
      // Before the first line, for example when the song starts again.
      if (_scroll.offset == 0) return;
      if (still) return _scroll.jumpTo(0);
      _scroll.animateTo(0, duration: duration, curve: Curves.easeOut);
      return;
    }
    // Only this list: Scrollable.ensureVisible would move the whole page too.
    _scroll.position.ensureVisible(
      line,
      alignment: 0.5,
      duration: duration,
      curve: Curves.easeOut,
    );
  }

  bool _onScroll(UserScrollNotification notification) {
    _paused?.cancel();
    _paused = Timer(_pause, _resume);
    return true;
  }

  void _resume() {
    _paused?.cancel();
    _paused = null;
    _follow();
  }

  @override
  Widget build(BuildContext context) {
    final lines = ref.watch(syncedLyricsProvider);
    final current = ref.watch(currentLyricLineProvider);
    ref.listen(currentLyricLineProvider, (_, _) => _followAfterBuild());
    final seek = ref.read(playbackViewModelProvider.notifier).seek;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 320),
      // For the ink of the lines, above the colour of the panel.
      child: Material(
        type: MaterialType.transparency,
        child: NotificationListener<UserScrollNotification>(
          onNotification: _onScroll,
          child: SingleChildScrollView(
            controller: _scroll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, line) in lines.indexed)
                  _Line(
                    line.words,
                    key: _keys.putIfAbsent(index, GlobalKey.new),
                    isCurrent: index == current,
                    onTap: () {
                      seek(line.time);
                      _resume();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(
    this.words, {
    required this.isCurrent,
    required this.onTap,
    super.key,
  });

  final String words;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isCurrent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: AppMotion.isOff(context)
              ? Duration.zero
              : AppMotion.highlight,
          constraints: const BoxConstraints(minHeight: 48),
          // Neither this nor the colour moves the lines, as a larger or bolder
          // text would.
          decoration: BoxDecoration(
            color: isCurrent
                ? AppColors.primary30
                : AppColors.primary30.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: TweenAnimationBuilder(
            tween: ColorTween(
              end: isCurrent ? AppColors.accentLight : AppColors.text50,
            ),
            duration: AppMotion.isOff(context)
                ? Duration.zero
                : AppMotion.highlight,
            builder: (context, color, _) => words.isEmpty
                ? Icon(
                    Icons.music_note,
                    size: 20,
                    color: color,
                    semanticLabel: context.l10n.instrumental,
                  )
                : Text(
                    words,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
