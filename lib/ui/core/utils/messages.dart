import 'package:flutter/material.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';

/// What to tell the user about [error]. Server messages are not shown.
String describeError(BuildContext context, Object? error) {
  final l10n = context.l10n;
  if (error is! ApiException) return l10n.errorUnknown;
  return switch (error.kind) {
    ApiErrorKind.network => l10n.errorNetwork,
    ApiErrorKind.timeout => l10n.errorTimeout,
    ApiErrorKind.unauthorized => l10n.errorUnauthorized,
    ApiErrorKind.notFound => l10n.errorNotFound,
    ApiErrorKind.conflict => l10n.errorConflict,
    ApiErrorKind.rateLimited => l10n.errorRateLimited,
    ApiErrorKind.rejected => l10n.errorRejected,
    ApiErrorKind.server || ApiErrorKind.badResponse => l10n.errorServer,
  };
}

void showNotice(BuildContext context, String message) =>
    showNoticeOn(ScaffoldMessenger.of(context), message);

/// For a message that outlives the screen it comes from.
void showNoticeOn(ScaffoldMessengerState messenger, String message) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.text,
            fontSize: 16,
          ),
        ),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryStrong,
        margin: const EdgeInsets.all(20),
      ),
    );
}
