import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/models/session.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/data/services/preferences.dart';
import 'package:mmusic/data/services/share_sheet.dart';
import 'package:mmusic/routing/app_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_theme.dart';
import 'package:mmusic/ui/features/player/widgets/playback_error_notice.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_audio_player.dart';
import 'fake_backend.dart';
import 'fake_share_sheet.dart';
import 'memory_response_cache.dart';
import 'memory_session_store.dart';
import 'test_container.dart';

/// The real app on top of a [FakeBackend] and a [FakeAudioPlayer].
class TestApp {
  TestApp(this.backend, {String? token, this.locale = const Locale('vi')})
    : store = MemorySessionStore(token);

  final FakeBackend backend;
  final Locale locale;
  final MemorySessionStore store;
  final cache = MemoryResponseCache();
  final player = FakeAudioPlayer();
  final shareSheet = FakeShareSheet();
  late final songHandler = SongHandler(player: player);

  /// Set by [open].
  late final SharedPreferences preferences;

  late final container = testContainer(
    backend: backend,
    store: store,
    cache: cache,
    overrides: [
      sharedPreferencesProvider.overrideWith((_) => preferences),
      songHandlerProvider.overrideWith((_) => songHandler),
      shareSheetProvider.overrideWithValue(shareSheet),
    ],
  );

  AuthRepository get auth => container.read(authRepositoryProvider.notifier);
  Session get session => container.read(authRepositoryProvider);
  HistoryRepository get history =>
      container.read(historyRepositoryProvider.notifier);
  List<String> get historyIds => container.read(historyRepositoryProvider);
  CatalogRepository get catalog => container.read(catalogRepositoryProvider);

  /// Shows [home] on a tall phone, with an empty history.
  Future<void> open(WidgetTester tester, Widget home) async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    await pumpTall(tester, wrap(home));
  }

  Widget wrap(Widget home) => UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      // The theme is made once, for the platform of the first test in a file.
      theme: appTheme.copyWith(platform: defaultTargetPlatform),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (_, child) => PlaybackErrorNotice(child: child!),
      routerConfig: _router(home),
    ),
  );

  /// The routes of the app, with [home] in place of the tabs.
  GoRouter _router(Widget home) {
    final router = createRouter(
      isLoggedIn: () => session.isLoggedIn,
      initialLocation: Routes.home,
      home: home,
    );
    container.listen(
      authRepositoryProvider.select((session) => session.isLoggedIn),
      (_, isLoggedIn) {
        if (!isLoggedIn) leavePrivateScreen(router);
      },
    );
    return router;
  }
}

/// A tall phone, so that forms fit without scrolling.
Future<void> pumpTall(WidgetTester tester, Widget app) async {
  tester.view.physicalSize = const Size(480, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app);
}

/// Taps something that asks the server, and waits for the answer to show.
Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await settleAnswers(tester);
}

/// Waits for the fake server and then for the screen. `pumpAndSettle` alone
/// can stop between the parts of an answer, when nothing moves on screen.
Future<void> settleAnswers(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
  await tester.pumpAndSettle();
}
