import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:mmusic/app.dart';
import 'package:mmusic/audio/play_counter.dart';
import 'package:mmusic/audio/playback_memory.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/config/app_config.dart';
import 'package:mmusic/config/font_licence.dart';
import 'package:mmusic/config/logging.dart';
import 'package:mmusic/config/startup_error_app.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/services/preferences.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _log = Logger('main');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureLogging();
  installErrorHandler();
  registerFontLicence();
  try {
    AppConfig.apiBaseUrl;
    await _start();
  } on ConfigurationException catch (error) {
    _log.severe('Unusable configuration', error);
    runApp(
      StartupErrorApp(
        title: _startupTexts().startupMisconfigured,
        message: error.message,
      ),
    );
  } catch (error, stack) {
    _log.severe('Start failed', error, stack);
    // Better than staying on an empty screen.
    runApp(
      StartupErrorApp(
        title: _startupTexts().startupFailed,
        message: _startupTexts().startupFailedHint,
      ),
    );
  }
}

/// The error screen is shown without the app around it that picks the language.
AppLocalizations _startupTexts() => lookupAppLocalizations(
  basicLocaleListResolution(
    WidgetsBinding.instance.platformDispatcher.locales,
    AppLocalizations.supportedLocales,
  ),
);

Future<void> _start() async {
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final songHandler = await AudioService.init(
    builder: SongHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'huflit.edu.vn.mmusic',
      androidNotificationChannelName: 'MMusic',
      androidNotificationIcon: 'drawable/ic_notification',
      androidNotificationOngoing: true,
      androidShowNotificationBadge: true,
    ),
  );

  final preferences = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    // The API client repeats what is safe to repeat; the rest is up to the user.
    retry: (_, _) => null,
    overrides: [
      sharedPreferencesProvider.overrideWithValue(preferences),
      songHandlerProvider.overrideWithValue(songHandler),
    ],
  );
  unawaited(_configureAudioSession());
  // Not awaited: the app is usable while these ask the server.
  unawaited(container.read(authRepositoryProvider.notifier).restore());
  unawaited(container.read(playbackMemoryProvider).start());
  container.read(playCounterProvider).start();

  runApp(
    UncontrolledProviderScope(container: container, child: const MMusicApp()),
  );
}

/// Pauses for phone calls and when headphones are unplugged. The app works
/// without it, so a failure is only logged.
Future<void> _configureAudioSession() async {
  try {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  } catch (error) {
    _log.warning('Audio session not configured', error);
  }
}
