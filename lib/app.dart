import 'package:flutter/material.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/features/player/widgets/playback_error_notice.dart';
import 'package:mmusic/ui/features/shell/view/splash_view.dart';

class MMusicApp extends StatelessWidget {
  const MMusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Music MFA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: TColor.bg,
        textTheme: Theme.of(context).textTheme.apply(
          bodyColor: TColor.primaryText,
          displayColor: TColor.primaryText,
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: TColor.primary),
        useMaterial3: false,
      ),
      builder: (_, child) => PlaybackErrorNotice(child: child!),
      home: const SplashView(),
    );
  }
}
