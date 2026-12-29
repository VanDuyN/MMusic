import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/ui/features/profile/view/profile_view.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';

const _email = 'an@example.com';

Handler _profile(String name) =>
    (_) => json({
      'status': true,
      'data': {'email': _email, 'name': name, 'image': ''},
    });

Future<TestApp> _open(
  WidgetTester tester,
  Map<String, Handler> handlers,
) async {
  final app = TestApp(
    FakeBackend({'getDataUser': _profile('An'), ...handlers}),
    token: fakeToken(_email),
  );
  await app.open(tester, const ProfileView());
  await tester.runAsync(app.auth.restore);
  await tester.pumpAndSettle();
  return app;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.runAsync(() async {
    await tester.tap(finder);
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new name shows on the profile', (tester) async {
    final app = await _open(tester, {'updateName': _profile('Bình')});
    await _tap(tester, find.text('An'));
    await tester.enterText(find.byType(TextFormField), ' Bình ');
    await _tap(tester, find.text('Lưu'));

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Bình'), findsOneWidget);
    expect(bodyOf(app.backend.requests.last), {
      'email': _email,
      'name': 'Bình',
    });
  });

  testWidgets('a name that was not saved can be tried again', (tester) async {
    await _open(tester, {'updateName': (_) => json({}, status: 500)});
    await _tap(tester, find.text('An'));
    await tester.enterText(find.byType(TextFormField), '  ');
    await _tap(tester, find.text('Lưu'));
    expect(find.text('Vui lòng nhập họ và tên'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Bình');
    await _tap(tester, find.text('Lưu'));
    expect(find.textContaining('Máy chủ đang gặp sự cố'), findsOneWidget);
    expect(find.text('Bình'), findsOneWidget);
  });

  group('the password', () {
    Future<TestApp> change(WidgetTester tester, Handler answer) async {
      final app = await _open(tester, {'changePassword': answer});
      await _tap(tester, find.text('Mật khẩu'));
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'the old one');
      await tester.enterText(fields.at(1), 'the new one');
      await tester.enterText(fields.at(2), 'the new one');
      await _tap(tester, find.widgetWithText(ElevatedButton, 'Đổi mật khẩu'));
      return app;
    }

    testWidgets('is changed and the screen closes', (tester) async {
      final app = await change(tester, (_) => json({'status': true}));
      expect(bodyOf(app.backend.requests.last), {
        'email': _email,
        'currentPassword': 'the old one',
        'newPassword': 'the new one',
      });
      expect(find.textContaining('Đã đổi mật khẩu'), findsOneWidget);
      expect(find.byType(ProfileView), findsOneWidget);
      expect(app.session.isLoggedIn, isTrue);
    });

    testWidgets('stays when the current one is wrong', (tester) async {
      final app = await change(tester, (_) => json({}, status: 403));
      expect(find.text('Mật khẩu hiện tại không đúng.'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(3));
      expect(app.session.isLoggedIn, isTrue);
    });
  });
}
