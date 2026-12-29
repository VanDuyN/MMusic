import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:mmusic/app.dart';
import 'package:mmusic/config/app_config.dart';
import 'package:mmusic/config/configuration_error_app.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/data/services/api_client.dart';
import 'package:mmusic/data/services/session_store.dart';
import 'package:mmusic/services/song_handler.dart';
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
  final auth = AuthRepository(
    api,
    SecureSessionStore(await SharedPreferences.getInstance()),
  );
  final favourites = FavouritesRepository(api, auth);
  // Not awaited: the app is usable while the profile is being fetched.
  unawaited(auth.restore());

  runApp(
    MMusicApp(
      auth: auth,
      catalog: CatalogRepository(api),
      favourites: favourites,
      songHandler: songHandler,
    ),
  );
}
