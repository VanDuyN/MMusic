import 'package:flutter/material.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:provider/provider.dart';

/// Tells the user, once, when their session has ended by itself.
class SessionNotice extends StatefulWidget {
  const SessionNotice({super.key, required this.child});

  final Widget child;

  @override
  State<SessionNotice> createState() => _SessionNoticeState();
}

class _SessionNoticeState extends State<SessionNotice> {
  late final _auth = context.read<AuthRepository>();

  @override
  void initState() {
    super.initState();
    _auth.addListener(_scheduleCheck);
    _scheduleCheck();
  }

  @override
  void dispose() {
    _auth.removeListener(_scheduleCheck);
    super.dispose();
  }

  void _scheduleCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_auth.takeSessionExpired()) return;
      showNotice(context, 'Phiên đăng nhập đã hết hạn.');
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
