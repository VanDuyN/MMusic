import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:mmusic/config/app_config.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/catalogue.dart';
import 'package:mmusic/data/models/lyrics.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/data/repositories/playlists_repository.dart';
import 'package:mmusic/data/repositories/sharing_repository.dart';
import 'package:mmusic/data/repositories/suggestions_repository.dart';
import 'package:mmusic/data/search/name_index.dart';
import 'package:mmusic/data/services/api_client.dart';
import 'package:mmusic/data/services/preferences.dart';
import 'package:mmusic/data/services/response_cache.dart';
import 'package:mmusic/data/services/session_store.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/support/memory_preferences.dart';
import '../test/support/memory_response_cache.dart';
import '../test/support/memory_session_store.dart';

/// The app's data layer against a running mmusic-backend, so that a change of
/// the API on either side is noticed. Not part of `flutter test`: see
/// the README for how to run it.
void main() {
  const password = 'only-for-this-test';
  final email = 'app-${DateTime.now().microsecondsSinceEpoch}@example.com';
  late ProviderContainer app;
  late MemorySessionStore store;
  late SharedPreferences preferences;

  setUpAll(() async {
    // It creates an account, which must never happen on a real server.
    final host = Uri.parse(AppConfig.apiBaseUrl).host;
    if (host != 'localhost' && host != '127.0.0.1') {
      fail('Run this only against a backend on this computer, not $host');
    }
    store = MemorySessionStore();
    preferences = await memoryPreferences();
    app = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        responseCacheProvider.overrideWithValue(MemoryResponseCache()),
        sessionStoreProvider.overrideWithValue(store),
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
    );
  });
  tearDownAll(() => app.dispose());

  AuthRepository auth() => app.read(authRepositoryProvider.notifier);
  CatalogRepository catalog() => app.read(catalogRepositoryProvider);

  test('reads the catalogue, and its parts agree', () async {
    final all = await catalog().all();
    expect(all.songs, isNotEmpty);
    expect(all.albums, isNotEmpty);
    expect(catalog().usesSavedCopy, isFalse);
    for (final song in all.songs) {
      expect([
        song.id,
        song.name,
        song.audio,
        song.artistName,
      ], everyElement(isNotEmpty));
    }

    final song = all.songs.first;
    final byArtist = await catalog().songsByArtist(song.artistIds.first);
    final byCategory = await catalog().songsByCategory(song.categoryIds.first);
    expect(byArtist, contains(song));
    expect(byCategory, contains(song));

    final ids = [all.songs.last.id, song.id];
    final byIds = await catalog().songsByIds(ids);
    expect([for (final song in byIds) song.id], ids);
  });

  test('reads lyrics that follow the music', () async {
    final songs = await catalog().songs();
    final synced = songs.where((song) => song.syncedLyrics.isNotEmpty);
    expect(synced, isNotEmpty);
    for (final song in synced) {
      expect(song.lyrics, isNotEmpty);
      expect(parseSyncedLyrics(song.syncedLyrics), isNotEmpty);
    }
  });

  test('finds songs by the page, by the rule the device has too', () async {
    final all = await catalog().songs();
    final artist = all.first.artistName;
    final byArtist = await catalog().searchSongs(artist.toUpperCase());
    expect(byArtist.isSaved, isFalse);
    expect(byArtist.songs, contains(all.first));

    final names = NameIndex(all, (song) => '${song.name} ${song.artistName}');
    for (final query in ['a', 'n h', artist, all.last.name, 'zzz']) {
      final found = <String>[];
      int? from = 0;
      while (from != null) {
        final page = await catalog().searchSongs(query, from: from, limit: 5);
        found.addAll([for (final song in page.songs) song.id]);
        from = page.next;
      }
      expect(found, [
        for (final song in names.find(query)) song.id,
      ], reason: query);
    }
  });

  test('does not send a list again that has not changed', () async {
    final api = app.read(apiClientProvider);
    final first = await api.get('getAllArist');
    expect(first.body, isNotNull);
    expect((await api.get('getAllArist', tag: first.tag)).body, isNull);
  });

  test('counts a play for the albums that have the song', () async {
    final album = (await catalog().albums()).last;
    await catalog().countPlay(album.songIds.first);
    await catalog().refresh();
    final after = await catalog().albums();
    expect(after.last.plays, album.plays + 1);
    expect(after.mostPlayedFirst.first.id, album.id);
  });

  test('serves the sound and pictures it names, and parts of them', () async {
    final song = (await catalog().songs()).first;
    final client = HttpClient();
    addTearDown(client.close);
    for (final path in [song.audio, song.image]) {
      final request = await client.getUrl(Uri.parse(AppConfig.mediaUrl(path)!));
      // Players ask for a part of a file when the user seeks.
      request.headers.set(HttpHeaders.rangeHeader, 'bytes=0-9');
      final response = await request.close();
      expect(response.statusCode, HttpStatus.partialContent, reason: path);
      expect(await response.expand((bytes) => bytes).length, 10);
    }
  });

  test('registers once, and says why not twice', () async {
    await auth().register(name: 'App', email: email, password: password);
    await expectLater(
      auth().register(name: 'App', email: email, password: password),
      _fails(ApiErrorKind.conflict),
    );
  });

  test('a wrong password is refused, the right one logs in', () async {
    await expectLater(
      auth().login(email: email, password: '$password!'),
      _fails(ApiErrorKind.unauthorized),
    );
    expect(app.read(authRepositoryProvider).isLoggedIn, isFalse);

    await auth().login(email: email, password: password);
    expect(app.read(authRepositoryProvider).user?.name, 'App');
    expect(store.token, isNotEmpty);

    await auth().rename('Renamed');
    expect(app.read(authRepositoryProvider).user?.name, 'Renamed');
  });

  test('keeps a favourite on the server', () async {
    final songId = (await catalog().songs()).first.id;
    final favourites = app.read(favouritesRepositoryProvider.notifier);
    await favourites.load();
    await favourites.toggle(songId);
    await favourites.load();
    expect(app.read(favouritesRepositoryProvider).ids, [songId]);

    await favourites.toggle(songId);
    await favourites.load();
    expect(app.read(favouritesRepositoryProvider).ids, isEmpty);
  });

  test('brings the listening history to another device', () async {
    final songs = await catalog().songs();
    final history = app.read(historyRepositoryProvider.notifier)
      ..add(songs.first.id)
      ..add(songs.last.id);
    await history.sync();
    final played = [songs.last.id, songs.first.id];
    expect(app.read(historyRepositoryProvider), played);

    // What a device that has just been set up starts with.
    await preferences.clear();
    app.invalidate(historyRepositoryProvider);
    expect(app.read(historyRepositoryProvider), isEmpty);
    await app.read(historyRepositoryProvider.notifier).sync();
    expect(app.read(historyRepositoryProvider), played);

    history.clear();
    await history.sync();
    await preferences.clear();
    app.invalidate(historyRepositoryProvider);
    await app.read(historyRepositoryProvider.notifier).sync();
    expect(app.read(historyRepositoryProvider), isEmpty);
  });

  test('suggests songs that the catalogue has', () async {
    final suggested = await app
        .read(suggestionsRepositoryProvider)
        .songIds(email: email, limit: 5);
    expect(suggested, hasLength(5));
    expect([
      for (final song in await catalog().songs()) song.id,
    ], containsAll(suggested));
  });

  test('keeps a playlist on the server', () async {
    final songs = await catalog().songs();
    final songId = songs.first.id;
    await app.read(playlistsRepositoryProvider.future);
    final playlists = app.read(playlistsRepositoryProvider.notifier);
    final created = await playlists.create('Evening');
    await playlists.addSong(created.id, songId);
    await playlists.rename(created.id, 'Night');
    await playlists.reload();
    final saved = (await app.read(playlistsRepositoryProvider.future)).single;
    expect(saved.name, 'Night');
    expect(saved.songIds, [songId]);

    final otherId = songs.last.id;
    await playlists.addSong(created.id, otherId);
    await playlists.moveSong(created.id, otherId, before: songId);
    await playlists.reload();
    final moved = (await app.read(playlistsRepositoryProvider.future)).single;
    expect(moved.songIds, [otherId, songId]);

    final code = await playlists.share(created.id);
    expect(await playlists.share(created.id), code);
    final sharing = app.read(sharingRepositoryProvider);
    final shared = await sharing.playlist(code);
    expect(shared.name, 'Night');
    expect([for (final song in shared.songs) song.id], [otherId, songId]);
    // The pages behind the links open the addresses of the app.
    for (final (page, address) in [
      ('songs/$songId', Routes.song(songId)),
      ('playlists/$code', Routes.sharedPlaylist(code)),
    ]) {
      expect(
        await _read('${AppConfig.apiBaseUrl}s/$page'),
        contains('href="mmusic://open$address"'),
      );
    }
    await playlists.stopSharing(created.id);
    await expectLater(
      sharing.playlist(code),
      throwsA(
        isA<ApiException>().having(
          (error) => error.kind,
          'kind',
          ApiErrorKind.notFound,
        ),
      ),
    );

    await playlists.removeSong(created.id, songId);
    await playlists.delete(created.id);
    await playlists.reload();
    expect(await app.read(playlistsRepositoryProvider.future), isEmpty);
  });

  test('the backend renews the token for the same account', () async {
    final body = await app.read(apiClientProvider).post('renewToken', {});
    expect(JwtDecoder.decode(body['token'] as String)['email'], email);
  });

  test(
    'a new password replaces the old, and logging out ends the token',
    () async {
      const next = '$password-2';
      await auth().changePassword(current: password, next: next);
      // Still logged in with the token of this device.
      await app.read(favouritesRepositoryProvider.notifier).load();
      expect(app.read(authRepositoryProvider).isLoggedIn, isTrue);

      final token = store.token;
      await auth().logout();
      expect(store.token, isNull);
      await expectLater(
        auth().login(email: email, password: password),
        _fails(ApiErrorKind.unauthorized),
      );

      final old = ApiClient(baseUrl: AppConfig.apiBaseUrl)..token = token;
      await expectLater(
        old.post('getAllFavourite', {'email': email}),
        _fails(ApiErrorKind.unauthorized),
      );
      await auth().login(email: email, password: next);
      expect(app.read(authRepositoryProvider).isLoggedIn, isTrue);
    },
  );

  test('deletes the account, after asking for the password', () async {
    const current = '$password-2';
    await expectLater(
      auth().deleteAccount(password: password),
      _fails(ApiErrorKind.rejected),
    );
    expect(app.read(authRepositoryProvider).isLoggedIn, isTrue);

    await auth().deleteAccount(password: current);
    expect(app.read(authRepositoryProvider).isLoggedIn, isFalse);
    expect(store.token, isNull);
    await expectLater(
      auth().login(email: email, password: current),
      _fails(ApiErrorKind.unauthorized),
    );
  });
}

Matcher _fails(ApiErrorKind kind) =>
    throwsA(isA<ApiException>().having((error) => error.kind, 'kind', kind));

Future<String> _read(String address) async {
  final client = HttpClient();
  try {
    final response = await (await client.getUrl(Uri.parse(address))).close();
    return await response.transform(utf8.decoder).join();
  } finally {
    client.close();
  }
}
