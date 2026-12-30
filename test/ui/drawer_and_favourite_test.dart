import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/ui/core/widgets/favourite_button.dart';
import 'package:mmusic/ui/features/auth/view/login_view.dart';
import 'package:mmusic/ui/features/home/widgets/app_drawer.dart';
import 'package:mmusic/ui/features/profile/view/profile_view.dart';
import 'package:mmusic/ui/features/shell/widgets/session_notice.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';

const email = 'an@example.com';

Map<String, Handler> handlers() => {
  'getDataUser': (_) => json({
    'status': true,
    'data': {'email': email, 'name': 'An', 'image': ''},
  }),
  'getAllFavourite': (_) => json({
    'status': true,
    'success': ['1'],
  }),
  for (final path in [
    'getAllSong',
    'getAllAlbum',
    'getAllArist',
    'getAllCategory',
  ])
    path: (_) => json({'status': true, 'success': <Object>[]}),
};

void main() {
  Future<TestApp> pump(
    WidgetTester tester,
    Widget child, {
    String? token,
    Map<String, Handler> overrides = const {},
  }) async {
    final app = TestApp(
      FakeBackend({...handlers(), ...overrides}),
      token: token,
    );
    await tester.runAsync(app.auth.restore);
    await app.open(tester, child);
    await tester.pumpAndSettle();
    return app;
  }

  testWidgets('drawer offers login when logged out', (tester) async {
    await pump(tester, const Scaffold(body: AppDrawer()));
    expect(find.text('Đăng nhập'), findsOneWidget);
    expect(find.text('Đăng xuất'), findsNothing);
    expect(find.text('0\nBài hát'), findsOneWidget);
  });

  testWidgets('drawer opens the profile and logs out', (tester) async {
    final app = await pump(
      tester,
      Scaffold(
        drawer: const AppDrawer(),
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            child: const Text('menu'),
          ),
        ),
      ),
      token: fakeToken(email),
    );
    await tester.tap(find.text('menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thông tin cá nhân'));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileView), findsOneWidget);
    expect(find.text('An'), findsOneWidget);
    expect(find.text(email), findsOneWidget);

    await tester.tap(find.byTooltip('Quay lại'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Huỷ'));
    await tester.pumpAndSettle();
    expect(app.session.isLoggedIn, isTrue);

    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Đăng xuất'));
    await tester.pumpAndSettle();
    expect(app.session.isLoggedIn, isFalse);
    expect(app.store.token, isNull);
  });

  testWidgets('an expired session is announced once', (tester) async {
    await pump(
      tester,
      const Scaffold(body: SessionNotice(child: SizedBox())),
      token: fakeToken(email, validFor: const Duration(hours: -1)),
    );
    expect(find.text('Phiên đăng nhập đã hết hạn.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Phiên đăng nhập đã hết hạn.'), findsNothing);
  });

  testWidgets('the heart leads a guest to login', (tester) async {
    await pump(tester, const Scaffold(body: FavouriteButton(songId: '1')));
    await tester.tap(find.byType(FavouriteButton));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('a refused change puts the heart back and says so', (
    tester,
  ) async {
    await pump(
      tester,
      const Scaffold(body: FavouriteButton(songId: '1')),
      token: fakeToken(email),
      overrides: {
        'deleteFavourite': (_) => json({'status': false}, status: 500),
      },
    );
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    await tester.tap(find.byType(FavouriteButton));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
