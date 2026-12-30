import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/features/auth/view/login_view.dart';
import 'package:mmusic/ui/features/auth/view/register_view.dart';
import 'package:mmusic/ui/features/playlists/view/playlist_view.dart';
import 'package:mmusic/ui/features/profile/view/profile_view.dart';
import 'package:mmusic/ui/features/settings/view/settings_view.dart';
import 'package:mmusic/ui/features/songs/view/favourite_songs_view.dart';
import 'package:mmusic/ui/features/songs/view/song_list_view.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';

const email = 'an@example.com';

Map<String, Handler> handlers() => {
  'login': (_) => json({'status': true, 'token': fakeToken(email)}),
  'getDataUser': (_) => json({
    'status': true,
    'data': {'email': email, 'name': 'An', 'image': ''},
  }),
  for (final path in [
    'getAllFavourite',
    'getAllPlaylist',
    'getAllSong',
    'getAllAlbum',
    'getAllArist',
    'getAllCategory',
    'getSongByIdArtist',
  ])
    path: (_) => json({'status': true, 'success': <Object>[]}),
};

void main() {
  late BuildContext home;

  Future<TestApp> start(WidgetTester tester, {String? token}) async {
    final app = TestApp(FakeBackend(handlers()), token: token);
    if (token != null) await tester.runAsync(app.auth.restore);
    await app.open(
      tester,
      Builder(
        builder: (context) {
          home = context;
          return const Scaffold(body: Text('home'));
        },
      ),
    );
    return app;
  }

  Future<void> logIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), email);
    await tester.enterText(find.byType(TextField).at(1), 'a password');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();
  }

  group('a screen that opens over another one', () {
    Animation<double> transition(WidgetTester tester, Finder screen) =>
        ModalRoute.of(tester.element(screen))!.animation!;

    for (final (platform, back) in [
      (TargetPlatform.android, false),
      (TargetPlatform.iOS, true),
    ]) {
      testWidgets('moves in and out on ${platform.name}', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        try {
          await start(tester);
          unawaited(home.push<void>(Routes.settings));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          final screen = find.byType(SettingsView);
          final route = ModalRoute.of(tester.element(screen))! as PageRoute;
          expect(route.transitionDuration, greaterThan(Duration.zero));
          expect(
            transition(tester, screen).value,
            allOf(greaterThan(0), lessThan(1)),
          );
          await tester.pumpAndSettle();
          expect(find.text('home'), findsNothing);

          if (back) {
            // The swipe back from the left edge.
            final finger = await tester.startGesture(const Offset(5, 600));
            for (var i = 0; i < 8; i++) {
              await finger.moveBy(const Offset(50, 0));
              await tester.pump(const Duration(milliseconds: 20));
            }
            await finger.up();
          } else {
            await tester.binding.handlePopRoute();
          }
          await tester.pumpAndSettle();
          expect(screen, findsNothing);
          expect(find.text('home'), findsOneWidget);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }

    testWidgets('returns to the screen it was opened from', (tester) async {
      await start(tester);
      unawaited(home.push<void>(Routes.settings));
      await tester.pumpAndSettle();
      unawaited(
        tester.element(find.byType(SettingsView)).push<void>(Routes.login),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LoginView), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsView), findsOneWidget);
    });

    testWidgets('is there within a frame or two when animations are off', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await start(tester);
      unawaited(home.push<void>(Routes.settings));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));
      expect(transition(tester, find.byType(SettingsView)).value, 1);
    });
  });

  testWidgets('what is below a private screen is private too', (tester) async {
    await start(tester);
    home.go(Routes.playlist('p1'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);

    await logIn(tester);
    expect(find.byType(PlaylistView), findsOneWidget);
    expect(find.text('Danh sách phát này không còn nữa'), findsOneWidget);
  });

  testWidgets('a private screen asks to log in, then opens', (tester) async {
    await start(tester);
    home.go(Routes.favourites);
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
    expect(find.byType(FavouriteSongsView), findsNothing);

    await logIn(tester);
    expect(find.byType(LoginView), findsNothing);
    expect(find.byType(FavouriteSongsView), findsOneWidget);

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('the way back survives a detour to registration', (tester) async {
    await start(tester);
    home.go(Routes.profile);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng ký ngay'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterView), findsOneWidget);
    await tester.tap(find.text('Đăng nhập ngay'));
    await tester.pumpAndSettle();
    await logIn(tester);
    expect(find.byType(ProfileView), findsOneWidget);
  });

  testWidgets('leaves a private screen when the session ends', (tester) async {
    final app = await start(tester, token: fakeToken(email));
    home.go(Routes.profile);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileView), findsOneWidget);

    await tester.runAsync(app.auth.logout);
    await tester.pumpAndSettle();
    expect(find.byType(ProfileView), findsNothing);
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('an id may hold any character', (tester) async {
    await start(tester);
    unawaited(home.push<void>(Routes.artist('a/b ?ê')));
    await tester.pumpAndSettle();
    final view = tester.widget<SongListView>(find.byType(SongListView));
    expect(view.listKey.id, 'a/b ?ê');
  });

  testWidgets('an unknown address leads home', (tester) async {
    await start(tester);
    home.go('/nowhere');
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });
}
