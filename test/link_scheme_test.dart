import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The backend's pages open `mmusic://open/...`; without these lines the phone
/// does not know which app that is.
void main() {
  test('Android knows the scheme of shared links', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(
      manifest,
      contains('<data android:scheme="mmusic" android:host="open" />'),
    );
    expect(manifest, contains('android.intent.category.BROWSABLE'));
  });

  test('iOS knows the scheme of shared links', () {
    expect(
      File('ios/Runner/Info.plist').readAsStringSync(),
      matches(
        RegExp(r'<key>CFBundleURLSchemes</key>\s*<array>\s*<string>mmusic<'),
      ),
    );
  });
}
