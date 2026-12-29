import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A name that is wrong only shows when the first song plays: by a crash.
void main() {
  test('the notification icon exists and stays in release builds', () {
    final icon = RegExp("androidNotificationIcon: 'drawable/([a-z_]+)'")
        .firstMatch(File('lib/main.dart').readAsStringSync())
        ?.group(1);
    expect(icon, isNotNull);

    const resources = 'android/app/src/main/res';
    expect(File('$resources/drawable/$icon.xml').existsSync(), isTrue);
    expect(
      File('$resources/raw/keep.xml').readAsStringSync(),
      contains('@drawable/$icon"'),
    );
  });
}
