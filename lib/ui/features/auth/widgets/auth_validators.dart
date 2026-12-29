import 'package:mmusic/ui/core/l10n/l10n.dart';

/// Same rules as the backend, so that most mistakes are caught before a
/// request is sent.
const minPasswordLength = 8;
const maxPasswordLength = 128;

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? validateName(AppLocalizations l10n, String? value) =>
    value == null || value.trim().isEmpty ? l10n.nameRequired : null;

String? validateEmail(AppLocalizations l10n, String? value) {
  if (value == null || value.trim().isEmpty) return l10n.emailRequired;
  return _emailPattern.hasMatch(value.trim()) ? null : l10n.emailInvalid;
}

String? validatePassword(AppLocalizations l10n, String? value) =>
    value == null || value.isEmpty ? l10n.passwordRequired : null;

String? validateNewPassword(AppLocalizations l10n, String? value) {
  if (value == null || value.isEmpty) return l10n.passwordRequired;
  if (value.length < minPasswordLength) {
    return l10n.passwordTooShort(minPasswordLength);
  }
  return value.length > maxPasswordLength
      ? l10n.passwordTooLong(maxPasswordLength)
      : null;
}

String? validateConfirmation(
  AppLocalizations l10n,
  String? value,
  String password,
) {
  if (value == null || value.isEmpty) return l10n.confirmationRequired;
  return value == password ? null : l10n.confirmationMismatch;
}
