import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:mmusic/app.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/config/app_config.dart';
import 'package:mmusic/config/configuration_error_app.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/data/services/api_client.dart';
import 'package:mmusic/data/services/session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final String baseUrl;
  try {
    baseUrl = AppConfig.apiBaseUrl;
  } on ConfigurationException catch (error) {
    debugPrint('$error');
    runApp(ConfigurationErrorApp(message: error.message));
    return;
  }
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final songHandler = await AudioService.init(
    builder: SongHandler.new,
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'huflit.edu.vn.mmusic',
      androidNotificationChannelName: 'Music MFA',
      androidNotificationOngoing: true,
      androidShowNotificationBadge: true,
    ),
  );

  final api = ApiClient(client: http.Client(), baseUrl: baseUrl);
  final preferences = await SharedPreferences.getInstance();
  final auth = AuthRepository(api, SecureSessionStore(preferences));
  final favourites = FavouritesRepository(api, auth);
  final history = HistoryRepository(preferences);
  songHandler.mediaItem.listen((song) {
    if (song != null) history.add(song.id);
  });
  unawaited(_configureAudioSession());
  // Not awaited: the app is usable while the profile is being fetched.
  unawaited(auth.restore());

  runApp(
    MMusicApp(
      auth: auth,
      catalog: CatalogRepository(api),
      favourites: favourites,
      history: history,
      songHandler: songHandler,
    ),
  );
}

/// Pauses for phone calls and when headphones are unplugged. The app works
/// without it, so a failure is only logged.
Future<void> _configureAudioSession() async {
  try {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
  } catch (error) {
    debugPrint('Audio session not configured: $error');
  }
}
