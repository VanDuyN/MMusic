import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/routing/app_router.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_theme.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';
import 'package:mmusic/ui/features/player/widgets/playback_error_notice.dart';

class MMusicApp extends ConsumerStatefulWidget {
  const MMusicApp({super.key});

  @override
  ConsumerState<MMusicApp> createState() => _MMusicAppState();
}

class _MMusicAppState extends ConsumerState<MMusicApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        unawaited(ref.read(sessionViewModelProvider.notifier).keepAlive());
        unawaited(ref.read(catalogueViewModelProvider.notifier).catchUp());
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MMusic',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: appTheme,
      builder: (_, child) => PlaybackErrorNotice(child: child!),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
