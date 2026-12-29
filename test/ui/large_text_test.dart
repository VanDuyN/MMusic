import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/features/shell/view/main_tabs.dart';

import '../support/fake_backend.dart';
import '../support/logged_in_backend.dart';
import '../support/pump_app.dart';

/// A test fails by itself when something does not fit.
void main() {
  final backend = loggedInHandlers();

  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(360, 740), 1.3),
    (Size(360, 740), 2.0),
    // A tablet on its side: Android 16 ignores the portrait lock there.
    (Size(1280, 800), 1.0),
  ]) {
    group('${size.width.round()} wide, text x$scale:', () {
      Future<TestApp> open(WidgetTester tester, {bool loggedIn = true}) async {
        final app = TestApp(
          FakeBackend(backend),
          token: loggedIn ? fakeToken('a@b.c') : null,
        );
        await tester.runAsync(app.auth.restore);
        await app.open(tester, const MainTabs());
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await settleAnswers(tester);
        return app;
      }

      testWidgets('drawer', (tester) async {
        await open(tester);
        final homes = find.byWidgetPredicate(
          (widget) => widget is Scaffold && widget.drawer != null,
        );
        tester.state<ScaffoldState>(homes).openDrawer();
        await settleAnswers(tester);
        expect(find.text('Đăng xuất'), findsOneWidget);
      });

      for (var tab = 0; tab < 3; tab++) {
        testWidgets('tab $tab', (tester) async {
          await open(tester);
          await tester.tap(find.byType(Tab).at(tab));
          await settleAnswers(tester);
          for (var i = 0; i < 4; i++) {
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -300),
              warnIfMissed: false,
            );
            await tester.pumpAndSettle();
          }
        });
      }

      for (final route in [
        Routes.settings,
        Routes.notifications,
        Routes.login,
        Routes.register,
        Routes.profile,
        Routes.changePassword,
        Routes.deleteAccount,
        Routes.favourites,
        Routes.playlists,
        Routes.playlist('p1'),
        Routes.album('b1'),
        Routes.artist('a1'),
        Routes.category('c1'),
      ]) {
        testWidgets(route, (tester) async {
          await open(
            tester,
            loggedIn: route != Routes.login && route != Routes.register,
          );
          tester.element(find.byType(MainTabs)).go(route);
          await settleAnswers(tester);
          expect(find.byType(MainTabs), findsNothing);
        });
      }

      testWidgets('player and mini player', (tester) async {
        final app = await open(tester);
        final songs = await tester.runAsync(app.catalog.songs);
        await app.songHandler.playSongs(songs!);
        await settleAnswers(tester);
        tester.element(find.byType(MainTabs)).go(Routes.player);
        await settleAnswers(tester);
      });
    });
  }
}
