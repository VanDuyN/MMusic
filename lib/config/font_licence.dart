import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Packages bring their licences along by themselves; the bundled font does not.
void registerFontLicence() => LicenseRegistry.addLicense(() async* {
  final text = await rootBundle.loadString('assets/fonts/LICENSE.txt');
  yield LicenseEntryWithLineBreaks(const ['Roboto'], text);
});
