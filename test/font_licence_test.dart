import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/config/font_licence.dart';

void main() {
  testWidgets('the licence of the bundled font is on the licence page', (
    tester,
  ) async {
    registerFontLicence();
    final roboto = await tester.runAsync(
      () => LicenseRegistry.licenses.firstWhere(
        (entry) => entry.packages.contains('Roboto'),
      ),
    );
    final text = roboto!.paragraphs.map((part) => part.text).join('\n');
    expect(text, contains('Apache License'));
  });
}
