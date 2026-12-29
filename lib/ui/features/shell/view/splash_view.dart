import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';

/// The logo for two seconds, then the app.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack);
    _timer = Timer(const Duration(seconds: 2), () => context.go(Routes.home));
  }

  @override
  void dispose() {
    _timer.cancel();
    // Nothing else brings the status bar back on iOS.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset('assets/img/logo_app.png', width: 500, height: 500),
    );
  }
}
