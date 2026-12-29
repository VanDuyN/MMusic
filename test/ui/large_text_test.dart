import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/features/shell/view/main_tabs.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';
import '../support/sample_catalogue.dart';

/// A test fails by itself when something does not fit.
void main() {
  final backend = {
    ...catalogueHandlers(),
    'getDataUser': (_) => json({
      'status': true,
      'data': {'email': 'a@b.c', 'name': 'Người Dùng'},
    }),
    'getAllFavourite': (_) => json({
      'status': true,
      'success': ['s1'],
    }),
    'getAllPlaylist': (_) => json({
      'status': true,
      'success': [
        {
          '_id': 'p1',
          'name': 'Đi đường',
          'songs': ['s1', 's2'],
        },
      ],
    }),
  };

  for (final (size, scale) in const [
    (Size(320, 568), 1.0),
    (Size(360, 740), 1.3),
    (Size(360, 740), 2.0),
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
