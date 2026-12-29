import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/config/app_config.dart';
import 'package:mmusic/config/startup_error_app.dart';

void main() {
  group('resolveBaseUrl', () {
    String resolve(
      String value, {
      bool isRelease = false,
      TargetPlatform platform = TargetPlatform.android,
    }) => AppConfig.resolveBaseUrl(
      value,
      platform: platform,
      isRelease: isRelease,
    );
    final isRefused = throwsA(isA<ConfigurationException>());

    test('debug without a value uses the development machine', () {
      expect(resolve(''), 'http://10.0.2.2:3000/');
      expect(
        resolve('', platform: TargetPlatform.iOS),
        'http://localhost:3000/',
      );
    });

    test('debug accepts http', () {
      expect(resolve('http://192.168.1.20:3000'), 'http://192.168.1.20:3000/');
    });

    test('release without a value is refused', () {
      expect(() => resolve('', isRelease: true), isRefused);
      expect(() => resolve('  ', isRelease: true), isRefused);
    });

    test('release with http is refused, whatever the case or host', () {
      for (final value in [
        'http://api.test',
        'HTTP://api.test/',
        'http://localhost:3000/',
      ]) {
        expect(() => resolve(value, isRelease: true), isRefused, reason: value);
      }
    });

    test('release with https is accepted', () {
      expect(
        resolve('https://api.test/v1', isRelease: true),
        'https://api.test/v1/',
      );
    });

    test('the trailing slash is added exactly once', () {
      expect(resolve('https://a.test'), 'https://a.test/');
      expect(resolve(' https://a.test/ '), 'https://a.test/');
    });

    test('values that are not web addresses are refused in any mode', () {
      for (final value in [
        '192.168.1.20:3000',
        'ftp://a.test',
        'https://',
        'abc',
      ]) {
        expect(() => resolve(value), isRefused, reason: value);
      }
    });
  });

  testWidgets('a bad configuration is explained on screen', (tester) async {
    await tester.pumpWidget(
      const StartupErrorApp(title: 'Title', message: 'why'),
    );
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('why'), findsOneWidget);
  });

  test('the example profiles are usable', () {
    String address(String profile) {
      final file = File('env/$profile.example.json').readAsStringSync();
      final values = jsonDecode(file) as Map<String, Object?>;
      return values['API_BASE_URL']! as String;
    }

    for (final (profile, isRelease) in [('dev', false), ('prod', true)]) {
      expect(
        AppConfig.resolveBaseUrl(
          address(profile),
          platform: TargetPlatform.android,
          isRelease: isRelease,
        ),
        '${address(profile)}/',
      );
    }
  });

  group('mediaUrl', () {
    test('joins relative paths, with or without a leading slash', () {
      expect(
        AppConfig.mediaUrl('images/a.png'),
        '${AppConfig.apiBaseUrl}images/a.png',
      );
      expect(
        AppConfig.mediaUrl('/images/a.png'),
        '${AppConfig.apiBaseUrl}images/a.png',
      );
    });

    test('keeps absolute URLs and rejects empty paths', () {
      expect(
        AppConfig.mediaUrl('https://cdn.test/a.png'),
        'https://cdn.test/a.png',
      );
      expect(AppConfig.mediaUrl(''), isNull);
    });
  });
}
