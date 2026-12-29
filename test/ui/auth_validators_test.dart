import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/features/auth/widgets/auth_validators.dart';

void main() {
  test('a new password has 8 to 128 characters', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(validateNewPassword(l10n, ''), l10n.passwordRequired);
    expect(validateNewPassword(l10n, 'a' * 7), l10n.passwordTooShort(8));
    expect(validateNewPassword(l10n, 'a' * 8), isNull);
    expect(validateNewPassword(l10n, 'a' * 128), isNull);
    expect(validateNewPassword(l10n, 'a' * 129), l10n.passwordTooLong(128));
  });
}
