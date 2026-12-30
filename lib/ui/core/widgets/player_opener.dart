import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';

/// Opens the player from something that shows the cover of a song. That cover,
/// and no other one, may then fly to the player and back.
mixin PlayerOpener<T extends StatefulWidget> on State<T> {
  /// The one the player was opened from. A screen can show the same song many
  /// times, but only one Hero with the same tag.
  static PlayerOpener? _last;

  /// From opening the player here until it is closed.
  bool get isOpen => _isOpen;
  bool _isOpen = false;
  Animation<double>? _covering;

  Future<void> openPlayer() async {
    if (AppMotion.isOff(context)) {
      await context.push<void>(Routes.player);
      return;
    }
    if (_last != this) _last?._close();
    _last = this;
    setState(() => _isOpen = true);
    await context.push<void>(Routes.player);
    if (!mounted || !_isOpen) return;
    // The player has only started to leave.
    final covering = ModalRoute.of(context)?.secondaryAnimation;
    if (covering == null || covering.isDismissed) return _close();
    _covering?.removeStatusListener(_onCovering);
    _covering = covering..addStatusListener(_onCovering);
  }

  void _onCovering(AnimationStatus status) {
    if (status.isDismissed) _close();
  }

  void _close() {
    _covering?.removeStatusListener(_onCovering);
    _covering = null;
    if (_last == this) _last = null;
    if (mounted) setState(() => _isOpen = false);
  }

  @override
  void dispose() {
    _covering?.removeStatusListener(_onCovering);
    if (_last == this) _last = null;
    super.dispose();
  }
}
