import 'package:flutter/foundation.dart';

/// The app was built with settings it must not run with.
class ConfigurationException implements Exception {
  const ConfigurationException(this.message);

  final String message;

  @override
  String toString() => 'ConfigurationException: $message';
}

/// Build-time configuration.
///
/// The backend address is set when the app is built or run:
///
/// ```sh
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.20:3000
/// flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com
/// ```
class AppConfig {
  const AppConfig._();

  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Base URL of the backend; always ends with a slash.
  ///
  /// Throws a [ConfigurationException] when the build has no usable address.
  /// `main` checks this before anything else runs.
  static final String apiBaseUrl = resolveBaseUrl(
    _definedBaseUrl,
    platform: defaultTargetPlatform,
    isRelease: kReleaseMode,
  );

  /// Debug and profile builds fall back to a backend on the development
  /// machine: the Android emulator reaches its host through 10.0.2.2, every
  /// other platform through localhost. They may use plain HTTP.
  ///
  /// Release builds send real passwords and tokens, so they need an explicit
  /// `https` address. This check is what enforces that: Dart's own HTTP client
  /// does not follow Android's cleartext setting or iOS App Transport Security.
  @visibleForTesting
  static String resolveBaseUrl(
    String defined, {
    required TargetPlatform platform,
    required bool isRelease,
  }) {
    final value = defined.trim();
    if (value.isEmpty) {
      if (isRelease) {
        throw const ConfigurationException(
          'API_BASE_URL is not set. Release builds need '
          '--dart-define=API_BASE_URL=https://...',
        );
      }
      return platform == TargetPlatform.android
          ? 'http://10.0.2.2:3000/'
          : 'http://localhost:3000/';
    }

    final uri = Uri.tryParse(value);
    final isHttp =
        uri != null && (uri.isScheme('http') || uri.isScheme('https'));
    if (!isHttp || uri.host.isEmpty) {
      throw ConfigurationException(
        'API_BASE_URL is not a valid http(s) address: "$value"',
      );
    }
    if (isRelease && !uri.isScheme('https')) {
      throw const ConfigurationException(
        'API_BASE_URL must start with https:// in a release build, because '
        'passwords and login tokens are sent to it.',
      );
    }
    return value.endsWith('/') ? value : '$value/';
  }

  /// Turns a media path from the API (`images/a.png`) into a full URL.
  /// Absolute URLs are returned unchanged; an empty path gives null.
  static String? mediaUrl(String path) {
    if (path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return apiBaseUrl + (path.startsWith('/') ? path.substring(1) : path);
  }
}
