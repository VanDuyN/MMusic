import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';
import 'package:mmusic/ui/core/view_models/playback_view_model.dart';
import 'package:mmusic/ui/features/player/view_model/lyrics_view_model.dart';

/// Lyrics that follow the music: the line being sung stands out and stays in
/// the middle, and tapping a line plays from there. When these are on a page
/// that scrolls, it moves as well as soon as that line is not on screen.
class SyncedLyrics extends ConsumerStatefulWidget {
  const SyncedLyrics({super.key});

  @override
  ConsumerState<SyncedLyrics> createState() => _SyncedLyricsState();
}

class _SyncedLyricsState extends ConsumerState<SyncedLyrics> {
  /// How long everything stays where the user scrolled it.
  static const _pause = Duration(seconds: 4);

  static const _duration = Duration(milliseconds: 300);

  /// What the page shows around the line, or around the lines when all of them
  /// fit.
  static const _margin = 25.0;

  final _scroll = ScrollController();

  /// By line. Each keeps its own, so that its colour can change gradually.
  final _keys = <int, GlobalKey>{};
  Timer? _paused;

  /// The scrolling of the page.
  ScrollPosition? _page;

  /// The opening of the page. Its cover is on its way to where it will be.
  Animation<double>? _opening;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = Scrollable.maybeOf(context)?.position;
    if (page != _page) {
      _page?.removeListener(_onPageMoved);
      _page = page?..addListener(_onPageMoved);
    }
    final opening = ModalRoute.of(context)?.animation;
    if (opening != _opening) {
      _opening?.removeStatusListener(_onOpening);
      _opening = opening?..addStatusListener(_onOpening);
    }
    // The room for the lines may have changed.
    MediaQuery.sizeOf(context);
    _followAfterBuild();
  }

  @override
  void dispose() {
    _page?.removeListener(_onPageMoved);
    _opening?.removeStatusListener(_onOpening);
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
    if (line is! RenderBox) {
      // Before the first line, for example when the song starts again.
      _move(_scroll.position, 0);
      return;
    }
    final list = _scroll.position;
    final target = RenderAbstractViewport.of(line)
        .getOffsetToReveal(line, 0.5)
        .offset
        .clamp(list.minScrollExtent, list.maxScrollExtent);
    _move(list, target);
    _showOnPage(line, list, target);
  }

  /// Moves the page when [line] will not be on screen as a whole once [list] is
  /// at [listTarget].
  void _showOnPage(RenderBox line, ScrollPosition list, double listTarget) {
    final page = _page;
    final lines = context.findRenderObject();
    if (page == null || !page.hasContentDimensions || lines is! RenderBox) {
      return;
    }
    if (_opening?.status == AnimationStatus.forward) return;
    final top = RenderAbstractViewport.of(lines)
        .getOffsetToReveal(lines, 0)
        .offset;
    final lineTop =
        top +
        line.localToGlobal(Offset.zero, ancestor: lines).dy +
        list.pixels -
        listTarget;
    final lineBottom = lineTop + line.size.height;
    final room = page.viewportDimension;
    if (lineTop >= page.pixels && lineBottom <= page.pixels + room) return;

    // All the lines if possible: the page then moves once, not at every line.
    final fits = lines.size.height + 2 * _margin <= room;
    final start = (fits ? top : lineTop) - _margin;
    final end = (fits ? top + lines.size.height : lineBottom) + _margin;
    _move(
      page,
      (lineTop < page.pixels ? start : end - room).clamp(
        page.minScrollExtent,
        page.maxScrollExtent,
      ),
    );
  }

  void _move(ScrollPosition position, double target) {
    if (position.pixels == target) return;
    if (AppMotion.isOff(context)) return position.jumpTo(target);
    position.animateTo(target, duration: _duration, curve: Curves.easeOut);
  }

  bool _onScroll(UserScrollNotification notification) {
    _wait();
    return true;
  }

  void _onPageMoved() {
    // Idle when it was not the user who moved it.
    if (_page?.userScrollDirection != ScrollDirection.idle) _wait();
  }

  void _onOpening(AnimationStatus status) {
    if (status.isCompleted) _followAfterBuild();
  }

  void _wait() {
    _paused?.cancel();
    _paused = Timer(_pause, _resume);
  }

  void _resume() {
    // Still under the finger.
    if (_isScrolledByUser(_page) || _isScrolledByUser(_scroll.position)) {
      return _wait();
    }
    _followNow();
  }

  static bool _isScrolledByUser(ScrollPosition? position) =>
      position != null &&
      position.isScrollingNotifier.value &&
      position.userScrollDirection != ScrollDirection.idle;

  void _followNow() {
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
                      _followNow();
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
