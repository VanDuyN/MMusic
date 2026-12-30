import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';

/// Fades from the previous [child] to a new one with another key.
class Crossfade extends StatelessWidget {
  const Crossfade({
    super.key,
    required this.child,
    this.duration = AppMotion.crossfade,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.isOff(context)) return child;
    return AnimatedSwitcher(
      duration: duration,
      reverseDuration: duration * 0.75,
      switchInCurve: AppMotion.curve,
      switchOutCurve: AppMotion.curve,
      layoutBuilder: (current, previous) => Stack(
        alignment: alignment,
        children: [
          // Only the new child can be touched and is read aloud.
          for (final child in previous) _layer(child, isOld: true),
          if (current != null) _layer(current, isOld: false),
        ],
      ),
      child: child,
    );
  }

  static Widget _layer(Widget child, {required bool isOld}) => IgnorePointer(
    key: child.key,
    ignoring: isOld,
    child: ExcludeSemantics(excluding: isOld, child: child),
  );
}

/// Fades its [child] in once, when it is first built.
class FadeIn extends StatefulWidget {
  const FadeIn({
    super.key,
    required this.child,
    this.enabled = true,
    this.delay = Duration.zero,
  });

  final Widget child;
  final bool enabled;
  final Duration delay;

  @override
  State<FadeIn> createState() => _FadeInState();
}

class _FadeInState extends State<FadeIn> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.delay + AppMotion.appear,
  );
  late final _opacity = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMilliseconds / _controller.duration!.inMilliseconds,
      1,
      curve: AppMotion.curve,
    ),
  );
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.enabled || AppMotion.isOff(context)) {
      _controller.value = 1;
    } else if (!_hasStarted) {
      _controller.forward();
    }
    _hasStarted = true;
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}
