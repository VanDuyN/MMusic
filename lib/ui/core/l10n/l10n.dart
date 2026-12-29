import 'package:flutter/widgets.dart';
import 'package:mmusic/ui/core/l10n/generated/app_localizations.dart';

export 'package:mmusic/ui/core/l10n/generated/app_localizations.dart';

extension LocalizedContext on BuildContext {
  /// The texts of the app in the language of the phone.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
