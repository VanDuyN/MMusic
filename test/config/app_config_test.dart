import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/config/app_config.dart';

void main() {
  group('resolveBaseUrl', () {
    test('defaults to the emulator host alias on Android', () {
      expect(
        AppConfig.resolveBaseUrl('', TargetPlatform.android),
        'http://10.0.2.2:3000/',
      );
    });

    test('defaults to localhost elsewhere', () {
      expect(
        AppConfig.resolveBaseUrl('', TargetPlatform.iOS),
        'http://localhost:3000/',
      );
    });

    test('uses the defined URL and adds the trailing slash once', () {
      for (final value in ['https://a.test', 'https://a.test/ ']) {
        expect(
          AppConfig.resolveBaseUrl(value, TargetPlatform.android),
          'https://a.test/',
        );
      }
    });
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
