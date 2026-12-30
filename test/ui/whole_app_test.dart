import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/app.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/routing/app_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/auth/view/login_view.dart';
import 'package:mmusic/ui/features/shell/view/main_tabs.dart';
import 'package:mmusic/ui/features/shell/view/splash_view.dart';
import 'package:mmusic/ui/features/songs/view/favourite_songs_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';
import '../support/sample_catalogue.dart';

const _email = 'an@example.com';

/// The widget that `main` starts, with the router the app itself uses.
void main() {
  Future<TestApp> start(
    WidgetTester tester, {
    Map<String, Handler> handlers = const {},
    Duration tokenAge = Duration.zero,
  }) async {
    final app = TestApp(
      FakeBackend({
        ...catalogueHandlers(),
        'getDataUser': (_) => json({
          'status': true,
          'data': {'email': _email, 'name': 'An', 'image': ''},
        }),
        'getAllFavourite': (_) => json({
          'status': true,
          'success': ['s2'],
        }),
        ...handlers,
      }),
      token: fakeToken(_email, age: tokenAge),
    );
    tester.platformDispatcher.localesTestValue = const [Locale('vi')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.runAsync(app.auth.restore);
    SharedPreferences.setMockInitialValues({});
    app.preferences = await SharedPreferences.getInstance();
    await pumpTall(
      tester,
      UncontrolledProviderScope(
        container: app.container,
        child: const MMusicApp(),
      ),
    );
    expect(find.byType(SplashView), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await settleAnswers(tester);
    return app;
  }

  Future<void> openFavourites(WidgetTester tester, TestApp app) async {
    app.container.read(routerProvider).go(Routes.favourites);
    await settleAnswers(tester);
    expect(find.byType(FavouriteSongsView), findsOneWidget);
  }

  testWidgets('starts on the logo and goes on to the tabs', (tester) async {
    await start(tester);
    expect(find.byType(SplashView), findsNothing);
    expect(find.byType(MainTabs), findsOneWidget);
    expect(find.text('Có Chàng Trai'), findsWidgets);
  });

  testWidgets('logging out leaves the favourites', (tester) async {
    final app = await start(tester);
    await openFavourites(tester, app);
    expect(find.text('Đêm Trăng'), findsOneWidget);

    await tester.runAsync(app.auth.logout);
    await settleAnswers(tester);
    expect(find.byType(FavouriteSongsView), findsNothing);
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('a removed favourite closes its gap and can be brought back', (
    tester,
  ) async {
    final app = await start(
      tester,
      handlers: {
        'getAllFavourite': (_) => json({
          'status': true,
          'success': ['s2', 's1'],
        }),
        for (final path in ['addFavourite', 'deleteFavourite'])
          path: (_) => json({'status': true}),
      },
    );
    await openFavourites(tester, app);
    List<String> songs() => tester
        .widgetList<SongTile>(find.byType(SongTile))
        .map((tile) => tile.song.id)
        .toList();
    expect(songs(), ['s2', 's1']);
    expect(
      tester.getCenter(find.byIcon(Icons.more_vert).first).dy,
      tester.getCenter(find.byTooltip('Bỏ yêu thích').first).dy,
    );
    final top = tester.getTopLeft(find.byType(SongTile).first).dy;
    final below = tester.getTopLeft(find.byType(SongTile).last).dy;

    await tester.tap(find.byTooltip('Bỏ yêu thích').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(
      tester.getTopLeft(find.byType(SongTile).last).dy,
      allOf(greaterThan(top), lessThan(below)),
    );
    await settleAnswers(tester);
    expect(songs(), ['s1']);

    await tapAndSettle(tester, find.text('Hoàn tác'));
    expect(songs(), ['s2', 's1']);

    // Not to the top when it was not there.
    await tapAndSettle(tester, find.byTooltip('Bỏ yêu thích').last);
    expect(songs(), ['s2']);
    await tapAndSettle(tester, find.text('Hoàn tác'));
    expect(songs(), ['s2', 's1']);
  });

  testWidgets('the last favourite is seen closing before the empty screen', (
    tester,
  ) async {
    final app = await start(
      tester,
      handlers: {
        'getAllFavourite': (_) => json({
          'status': true,
          'success': ['s1'],
        }),
        'deleteFavourite': (_) => json({'status': true}),
      },
    );
    await openFavourites(tester, app);
    final gap = find
        .ancestor(
          of: find.byType(SongTile),
          matching: find.byType(SizeTransition),
        )
        .first;
    final full = tester.getSize(find.byType(SongTile)).height;
    await tester.tap(find.byTooltip('Bỏ yêu thích'));
    var seen = 0;
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (find.byType(SongTile).evaluate().isEmpty) break;
      if (gap.evaluate().isEmpty) continue;
      final height = tester.getSize(gap).height;
      final opacity = tester
          .widget<FadeTransition>(
            find
                .descendant(of: gap, matching: find.byType(FadeTransition))
                .first,
          )
          .opacity
          .value;
      if (height < full * 0.6 && opacity > 0.5) seen++;
    }
    expect(seen, greaterThan(2));
    expect(find.byType(SongTile), findsNothing);
    await settleAnswers(tester);
    expect(find.text('Hoàn tác'), findsOneWidget);
  });

  testWidgets('all favourites play in their order', (tester) async {
    final app = await start(
      tester,
      handlers: {
        'getAllFavourite': (_) => json({
          'status': true,
          'success': ['s2', 's1'],
        }),
      },
    );
    await openFavourites(tester, app);
    await tapAndSettle(tester, find.text('Phát tất cả'));
    expect(app.songHandler.queue.value.map((it) => it.title), [
      'Đêm Trăng',
      'Có Chàng Trai',
    ]);
  });

  testWidgets('a favourite that could not be removed says so', (tester) async {
    final app = await start(
      tester,
      handlers: {
        'deleteFavourite': (_) => json({'status': false}, status: 500),
      },
    );
    await openFavourites(tester, app);
    await tapAndSettle(tester, find.byTooltip('Bỏ yêu thích'));
    expect(find.text('Đêm Trăng'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Hoàn tác'), findsNothing);
  });

  testWidgets('a favourite plays', (tester) async {
    final app = await start(tester);
    await openFavourites(tester, app);
    await tapAndSettle(tester, find.text('Đêm Trăng'));
    expect(app.songHandler.mediaItem.value?.id, 's2');
  });

  testWidgets('favourites and catalogue are asked for again after a failure', (
    tester,
  ) async {
    var isDown = true;
    Handler failing(Handler working) =>
        (request) =>
            isDown ? json({'status': false}, status: 500) : working(request);
    final app = await start(
      tester,
      handlers: {
        for (final path in ['getAllSong', 'getAllArist'])
          path: failing(catalogueHandlers()[path]!),
        'getAllFavourite': failing(
          (_) => json({
            'status': true,
            'success': ['s2'],
          }),
        ),
      },
    );
    await openFavourites(tester, app);
    expect(find.text('Đêm Trăng'), findsNothing);

    isDown = false;
    await tapAndSettle(tester, find.text('Thử lại'));
    expect(find.text('Đêm Trăng'), findsOneWidget);
    expect(find.text('Bích Phương'), findsOneWidget);
  });

  Future<void> comeBack(WidgetTester tester) async {
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settleAnswers(tester);
  }

  testWidgets('coming back to the app loads what failed before', (
    tester,
  ) async {
    var isDown = true;
    await start(
      tester,
      handlers: {
        'getAllSong': (request) => isDown
            ? json({'status': false}, status: 500)
            : catalogueHandlers()['getAllSong']!(request),
      },
    );
    expect(find.text('Có Chàng Trai'), findsNothing);
    await comeBack(tester);
    expect(find.text('Có Chàng Trai'), findsNothing);

    isDown = false;
    await comeBack(tester);
    expect(find.text('Có Chàng Trai'), findsWidgets);
  });

  testWidgets('coming back soon after does not ask again', (tester) async {
    var asked = 0;
    await start(
      tester,
      handlers: {
        'getAllSong': (request) {
          asked++;
          return catalogueHandlers()['getAllSong']!(request);
        },
      },
    );
    await comeBack(tester);
    expect(asked, 1);
  });

  testWidgets('coming back loads the favourites that failed before', (
    tester,
  ) async {
    var isDown = true;
    final app = await start(
      tester,
      handlers: {
        'getAllFavourite': (_) => isDown
            ? json({'status': false}, status: 500)
            : json({
                'status': true,
                'success': ['s2'],
              }),
      },
    );
    bool isMarked() =>
        app.container.read(favouritesRepositoryProvider).contains('s2');
    expect(isMarked(), isFalse);
    isDown = false;
    await comeBack(tester);
    expect(isMarked(), isTrue);

    final asked = app.backend.calls('getAllFavourite');
    await comeBack(tester);
    expect(app.backend.calls('getAllFavourite'), asked);
  });

  testWidgets('coming back tries again to prolong the session', (tester) async {
    final app = await start(
      tester,
      handlers: {
        'renewToken': (_) => json({'status': false}, status: 500),
      },
      tokenAge: const Duration(days: 2),
    );
    final before = app.backend.calls('renewToken');
    await comeBack(tester);
    expect(app.backend.calls('renewToken'), greaterThan(before));
  });

  testWidgets('the keyboard does not follow from search to another tab', (
    tester,
  ) async {
    await start(tester);
    Finder tab(String label) =>
        find.descendant(of: find.byType(TabBar), matching: find.text(label));
    final field = find.byType(TextField);

    await tapAndSettle(tester, tab('Tìm kiếm'));
    await tapAndSettle(tester, field);
    expect(tester.testTextInput.isVisible, isTrue);
    await tapAndSettle(tester, tab('Thư viện'));
    expect(tester.testTextInput.isVisible, isFalse);

    // Without a touch, as a screen reader does it.
    await tapAndSettle(tester, tab('Tìm kiếm'));
    expect(tester.testTextInput.isVisible, isFalse);
    await tapAndSettle(tester, field);
    tester.widget<TabBar>(find.byType(TabBar)).controller!.animateTo(0);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
