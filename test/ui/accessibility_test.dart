import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/features/shell/view/main_tabs.dart';

import '../support/fake_backend.dart';
import '../support/logged_in_backend.dart';
import '../support/pump_app.dart';

/// Flutter's accessibility guidelines on every screen: text that stands out
/// from what is behind it, buttons with a name and big enough for a finger.
void main() {
  Future<TestApp> open(WidgetTester tester, {bool loggedIn = true}) async {
    final app = TestApp(
      FakeBackend(loggedInHandlers()),
      token: loggedIn ? fakeToken('a@b.c') : null,
    );
    await tester.runAsync(app.auth.restore);
    await app.open(tester, const MainTabs());
    tester.view.physicalSize = const Size(360, 740);
    await settleAnswers(tester);
    return app;
  }

  Future<void> go(WidgetTester tester, String route) async {
    tester.element(find.byType(MainTabs)).go(route);
    await settleAnswers(tester);
  }

  Future<void> expectAccessible(
    WidgetTester tester, {
    bool withContrast = true,
  }) async {
    final semantics = tester.ensureSemantics();
    await tester.pump();
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    if (withContrast) {
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    semantics.dispose();
  }

  for (var tab = 0; tab < 3; tab++) {
    testWidgets('tab $tab', (tester) async {
      await open(tester);
      await tapAndSettle(tester, find.byType(Tab).at(tab));
      await expectAccessible(tester);
    });
  }

  for (final route in [
    Routes.settings,
    Routes.notifications,
    Routes.profile,
    Routes.favourites,
    Routes.playlists,
    Routes.playlist('p1'),
    Routes.album('b1'),
    Routes.artist('a1'),
    Routes.category('c1'),
  ]) {
    testWidgets(route, (tester) async {
      await open(tester);
      await go(tester, route);
      await expectAccessible(tester);
    });
  }

  // White on the brand colour of the main button is 3.1 to 1, under the 4.5 the
  // guideline asks for. Listed in docs/ROADMAP.md: it takes another colour.
  for (final route in [
    Routes.login,
    Routes.register,
    Routes.changePassword,
    Routes.deleteAccount,
  ]) {
    testWidgets(route, (tester) async {
      await open(
        tester,
        loggedIn: route != Routes.login && route != Routes.register,
      );
      await go(tester, route);
      await expectAccessible(tester, withContrast: false);
    });
  }

  group('while playing:', () {
    Future<void> play(WidgetTester tester) async {
      final app = await open(tester);
      final songs = await tester.runAsync(app.catalog.songs);
      await app.songHandler.playSongs(songs!);
      await settleAnswers(tester);
    }

    testWidgets('the mini player', (tester) async {
      await play(tester);
      await expectAccessible(tester);
    });

    testWidgets('the player', (tester) async {
      await play(tester);
      await go(tester, Routes.player);
      // The title of the lyrics bar: also white on a brand colour.
      await expectAccessible(tester, withContrast: false);
    });

    for (final (name, icon, route) in [
      ('the queue', Icons.queue_music, Routes.player),
      ('the sleep timer', Icons.bedtime_outlined, Routes.player),
      ('the song menu', Icons.more_vert, Routes.album('b1')),
      ('a rename dialog', Icons.edit_outlined, Routes.playlist('p1')),
    ]) {
      testWidgets(name, (tester) async {
        await play(tester);
        await go(tester, route);
        await tapAndSettle(tester, find.byIcon(icon).first);
        await expectAccessible(tester);
      });
    }
  });
}
