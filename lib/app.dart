import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/routing/app_router.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_theme.dart';
import 'package:mmusic/ui/features/player/widgets/playback_error_notice.dart';

class MMusicApp extends ConsumerWidget {
  const MMusicApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Music MFA',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: appTheme,
      builder: (_, child) => PlaybackErrorNotice(child: child!),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
