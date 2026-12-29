import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:provider/provider.dart';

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
  final MemorySessionStore store;
  final CatalogRepository catalog;
  late final AuthRepository auth;
  late final FavouritesRepository favourites;

  Widget wrap(Widget home) => MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider.value(value: favourites),
      Provider.value(value: catalog),
    ],
    child: MaterialApp(home: home),
  );
}

/// A tall phone, so that forms fit without scrolling.
Future<void> pumpTall(WidgetTester tester, Widget app) async {
  tester.view.physicalSize = const Size(480, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app);
}
