import 'package:flutter/foundation.dart';

/// Build-time configuration.
///
/// The backend address is set when the app is built or run:
///
/// ```sh
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.20:3000
/// ```
class AppConfig {
  const AppConfig._();

  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Base URL of the backend; always ends with a slash.
  static final String apiBaseUrl = resolveBaseUrl(
    _definedBaseUrl,
    defaultTargetPlatform,
  );

  /// Without an explicit URL, assume the backend runs on the development
  /// machine. The Android emulator reaches its host through 10.0.2.2; every
  /// other platform can use localhost.
  @visibleForTesting
  static String resolveBaseUrl(String defined, TargetPlatform platform) {
    final trimmed = defined.trim();
    if (trimmed.isEmpty) {
      return platform == TargetPlatform.android
          ? 'http://10.0.2.2:3000/'
          : 'http://localhost:3000/';
    }
    return trimmed.endsWith('/') ? trimmed : '$trimmed/';
  }

  /// Turns a media path from the API (`images/a.png`) into a full URL.
  /// Absolute URLs are returned unchanged; an empty path gives null.
  static String? mediaUrl(String path) {
    if (path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return apiBaseUrl + (path.startsWith('/') ? path.substring(1) : path);
  }
}
