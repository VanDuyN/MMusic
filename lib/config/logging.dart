import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

final _log = Logger('app');

/// Everything while developing. A release build only keeps [Level.SEVERE], the
/// failures nobody handled, and writes them to the log of the device; nothing
/// leaves the phone.
void configureLogging({bool isRelease = kReleaseMode}) {
  Logger.root.level = isRelease ? Level.SEVERE : Level.ALL;
  Logger.root.onRecord.listen((record) {
    debugPrint(formatRecord(record));
    if (record.stackTrace case final stack?) debugPrint('$stack');
  });
}

@visibleForTesting
String formatRecord(LogRecord record) {
  final error = record.error == null ? '' : ': ${record.error}';
  return '[${record.level.name}] ${record.loggerName}: '
      '${record.message}$error';
}

/// Logs what no other code caught, and lets the app go on. Errors while drawing
/// are reported by the framework itself, through `FlutterError.onError`.
///
/// This is the place to add a crash reporting service.
void installErrorHandler() {
  PlatformDispatcher.instance.onError = (error, stack) {
    _log.severe('Uncaught error', error, stack);
    return true;
  };
}
