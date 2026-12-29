import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/ui/features/player/widgets/playback_error_notice.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_audio_player.dart';
import 'fake_backend.dart';
import 'memory_session_store.dart';

/// The app's repositories on top of a [FakeBackend].
class TestApp {
  TestApp(this.backend, {String? token})
    : store = MemorySessionStore(token),
      catalog = CatalogRepository(backend.api) {
    auth = AuthRepository(backend.api, store);
    favourites = FavouritesRepository(backend.api, auth);
  }

  final FakeBackend backend;
  final player = FakeAudioPlayer();
  late final songHandler = SongHandler(player: player);

  /// Set by [open].
  late final HistoryRepository history;
  final MemorySessionStore store;
  final CatalogRepository catalog;
  late final AuthRepository auth;
  late final FavouritesRepository favourites;

  /// Shows [home] on a tall phone, with an empty history.
  Future<void> open(WidgetTester tester, Widget home) async {
    SharedPreferences.setMockInitialValues({});
    history = HistoryRepository(await SharedPreferences.getInstance());
    await pumpTall(tester, wrap(home));
  }

  Widget wrap(Widget home) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider.value(value: favourites),
      ChangeNotifierProvider.value(value: history),
      Provider.value(value: catalog),
      Provider.value(value: songHandler),
    ],
    child: MaterialApp(
      builder: (_, child) => PlaybackErrorNotice(child: child!),
      home: home,
    ),
  );
}

/// A tall phone, so that forms fit without scrolling.
Future<void> pumpTall(WidgetTester tester, Widget app) async {
  tester.view.physicalSize = const Size(480, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app);
}
