import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';

/// Tells the user, once, when their session has ended by itself.
class SessionNotice extends ConsumerStatefulWidget {
  const SessionNotice({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<SessionNotice> createState() => _SessionNoticeState();
}

class _SessionNoticeState extends ConsumerState<SessionNotice> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(
      sessionViewModelProvider.select((session) => session.expired),
      (_, expired) {
        if (expired) _scheduleNotice();
      },
      fireImmediately: true,
    );
  }

  /// Waits for the frame, because the session can end while one is built.
  void _scheduleNotice() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showNotice(context, context.l10n.sessionExpired);
      ref.read(sessionViewModelProvider.notifier).acknowledgeExpiry();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
