import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/features/auth/view/login_view.dart';
import 'package:mmusic/ui/features/auth/view/register_view.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';

const email = 'an@example.com';

Map<String, Handler> accountHandlers() => {
  'login': (_) => json({'status': true, 'token': fakeToken(email)}),
  'register': (_) => json({'status': true}, status: 201),
  'getDataUser': (_) => json({
    'status': true,
    'data': {'email': email, 'name': 'An', 'image': ''},
  }),
  'getAllFavourite': (_) => json({'status': true, 'success': <String>[]}),
};

/// A page with a button that opens the login screen on top of it.
Widget launcher() => Builder(
  builder: (context) => TextButton(
    onPressed: () => context.push<void>(Routes.login),
    child: const Text('open'),
  ),
);

void main() {
  Future<TestApp> openLogin(WidgetTester tester, FakeBackend backend) async {
    final app = TestApp(backend);
    await app.open(tester, launcher());
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return app;
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Finder button(String label) => find.widgetWithText(ElevatedButton, label);

  Future<void> logIn(WidgetTester tester) async {
    await tester.enterText(field('Email'), email);
    await tester.enterText(field('Mật khẩu'), 'irrelevant');
    await tester.tap(button('Đăng nhập'));
    await tester.pumpAndSettle();
  }

  testWidgets('login checks its fields before asking the server', (
    tester,
  ) async {
    final backend = FakeBackend(accountHandlers());
    await openLogin(tester, backend);
    await tester.enterText(field('Email'), 'not-an-email');
    await tester.tap(button('Đăng nhập'));
    await tester.pump();
    expect(find.text('Email không hợp lệ'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
    expect(backend.requests, isEmpty);
  });

  testWidgets('a successful login closes the screen', (tester) async {
    final app = await openLogin(tester, FakeBackend(accountHandlers()));
    await logIn(tester);
    expect(app.session.user?.name, 'An');
    expect(app.store.token, isNotNull);
    expect(find.byType(LoginView), findsNothing);
  });

  testWidgets('without "remember" the token is not stored', (tester) async {
    final app = await openLogin(tester, FakeBackend(accountHandlers()));
    await tester.tap(find.byType(CheckboxListTile));
    await logIn(tester);
    expect(app.session.isLoggedIn, isTrue);
    expect(app.store.token, isNull);
  });

  testWidgets('a refused login says why and can be retried', (tester) async {
    final backend = FakeBackend({
      ...accountHandlers(),
      'login': (_) => json({'status': false}, status: 401),
    });
    await openLogin(tester, backend);
    await logIn(tester);
    expect(find.text('Email hoặc mật khẩu không đúng.'), findsOneWidget);
    expect(button('Đăng nhập'), findsOneWidget);
  });

  testWidgets('why a login was refused stays until something is edited', (
    tester,
  ) async {
    final backend = FakeBackend({
      ...accountHandlers(),
      'login': (_) => json({'status': false}, status: 401),
    });
    await openLogin(tester, backend);
    await logIn(tester);
    final problem = find.descendant(
      of: find.byType(Form),
      matching: find.text('Email hoặc mật khẩu không đúng.'),
    );
    await tester.pump(const Duration(seconds: 10));
    expect(problem, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.enterText(field('Mật khẩu'), 'another');
    await tester.pump();
    expect(problem, findsNothing);
  });

  Future<void> fillRegistration(
    WidgetTester tester, {
    required String confirmation,
  }) async {
    await tester.tap(find.text('Đăng ký ngay'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Họ và tên'), 'An');
    await tester.enterText(field('Email'), email);
    await tester.enterText(field('Mật khẩu'), 'irrelevant');
    await tester.enterText(field('Xác nhận mật khẩu'), confirmation);
    await tester.tap(button('Đăng ký'));
    await tester.pumpAndSettle();
  }

  testWidgets('back from registration leads to login again', (tester) async {
    await openLogin(tester, FakeBackend(accountHandlers()));
    await tester.enterText(field('Email'), email);
    await tester.tap(find.text('Đăng ký ngay'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterView), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterView), findsNothing);
    expect(find.byType(LoginView), findsOneWidget);
    expect(find.text(email), findsOneWidget);
  });

  testWidgets('what is wrong with a field reads below its box', (tester) async {
    await openLogin(tester, FakeBackend(accountHandlers()));
    final box = tester.getRect(
      find.descendant(
        of: field('Email'),
        matching: find.byType(EditableText),
      ),
    );
    await tester.tap(button('Đăng nhập'));
    await tester.pumpAndSettle();
    final decoration = tester
        .widget<InputDecorator>(
          find.descendant(
            of: field('Email'),
            matching: find.byType(InputDecorator),
          ),
        )
        .decoration;
    expect(decoration.filled, isTrue);
    expect(
      tester.getTopLeft(find.text('Vui lòng nhập email')).dy,
      greaterThan(box.bottom + 8),
    );
  });

  testWidgets('register compares the two passwords', (tester) async {
    final backend = FakeBackend(accountHandlers());
    await openLogin(tester, backend);
    await fillRegistration(tester, confirmation: 'different');
    expect(find.text('Mật khẩu xác nhận không khớp'), findsOneWidget);
    expect(backend.requests, isEmpty);
  });

  testWidgets('register logs the new user in', (tester) async {
    final app = await openLogin(tester, FakeBackend(accountHandlers()));
    await fillRegistration(tester, confirmation: 'irrelevant');
    expect(app.session.isLoggedIn, isTrue);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('register reports an address already in use', (tester) async {
    final backend = FakeBackend({
      ...accountHandlers(),
      'register': (_) => json({'status': false}, status: 409),
    });
    await openLogin(tester, backend);
    await fillRegistration(tester, confirmation: 'irrelevant');
    expect(find.text('Email này đã được đăng ký.'), findsOneWidget);
  });

  testWidgets('account created but login failed: leads to login', (
    tester,
  ) async {
    final backend = FakeBackend({
      ...accountHandlers(),
      'login': (_) => json({'status': false}, status: 500),
    });
    await openLogin(tester, backend);
    await fillRegistration(tester, confirmation: 'irrelevant');
    expect(find.byType(LoginView), findsOneWidget);
    expect(find.text(email), findsOneWidget);
  });
}
