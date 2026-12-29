import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/features/auth/view/login_view.dart';
import 'package:mmusic/ui/features/library/view/library_view.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';
import '../support/sample_catalogue.dart';

void main() {
  Map<String, String> texts(String language) {
    final file = File('lib/ui/core/l10n/app_$language.arb').readAsStringSync();
    return {
      for (final MapEntry(:key, :value)
          in (jsonDecode(file) as Map<String, Object?>).entries)
        if (!key.startsWith('@')) key: value! as String,
    };
  }

  test('both languages have the same texts', () {
    expect(texts('en').keys, unorderedEquals(texts('vi').keys));
  });

  test('counts read well in English', () {
    final english = lookupAppLocalizations(const Locale('en'));
    expect(english.songCount(1), '1 song');
    expect(english.songCount(2), '2 songs');
  });

  test('a phone in another language gets English', () {
    expect(
      basicLocaleListResolution(const [
        Locale('fr'),
      ], AppLocalizations.supportedLocales),
      const Locale('en'),
    );
  });

  testWidgets('an English phone shows English', (tester) async {
    final app = TestApp(
      FakeBackend(catalogueHandlers()),
      locale: const Locale('en'),
    );
    await app.open(tester, const LibraryView());
    await tester.pumpAndSettle();
    expect(find.text('Your library'), findsOneWidget);
    expect(find.text('Recently played'), findsOneWidget);
  });

  testWidgets('and says in English what is wrong with a form', (tester) async {
    final app = TestApp(FakeBackend({}), locale: const Locale('en'));
    await app.open(tester, const LoginView());
    await tester.tap(find.widgetWithText(ElevatedButton, 'Log in'));
    await tester.pump();
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });
}
