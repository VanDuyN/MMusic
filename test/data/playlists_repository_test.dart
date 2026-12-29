import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/models/playlist.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/playlists_repository.dart';

import '../support/fake_backend.dart';
import '../support/memory_session_store.dart';
import '../support/test_container.dart';

Map<String, dynamic> _playlist(String id, String name, List<String> songs) => {
  '_id': id,
  'name': name,
  'songs': songs,
};

void main() {
  late FakeBackend backend;
  late AuthRepository auth;
  late PlaylistsRepository repository;
  late AsyncValue<List<Playlist>> Function() playlists;

  setUp(() {
    backend = FakeBackend({
      'getDataUser': (_) => json({
        'status': true,
        'data': {'email': 'a@b.c'},
      }),
      'getAllPlaylist': (_) => json({
        'status': true,
        'success': [
          _playlist('p2', 'Tối', ['1']),
          _playlist('p1', 'Sáng', []),
        ],
      }),
    });
    final container = testContainer(
      backend: backend,
      store: MemorySessionStore(fakeToken('a@b.c')),
    );
    auth = container.read(authRepositoryProvider.notifier);
    repository = container.read(playlistsRepositoryProvider.notifier);
    playlists = container.listen(playlistsRepositoryProvider, (_, _) {}).read;
  });

  Future<void> settle() async {
    do {
      await pumpEventQueue();
    } while (playlists().isLoading);
  }

  Future<void> logIn() async {
    await auth.restore();
    await settle();
  }

  List<String> names() => [for (final p in playlists().value!) p.name];

  void answer(String path, Object? playlist, {int status = 200}) =>
      backend.handlers[path] = (_) =>
          json({'status': status < 400, 'success': playlist}, status: status);

  Matcher throwsKind(ApiErrorKind kind) =>
      throwsA(isA<ApiException>().having((e) => e.kind, 'kind', kind));

  test('loads after login and empties after logout', () async {
    await settle();
    expect(playlists().value, isEmpty);
    expect(backend.requests, isEmpty);
    await logIn();
    expect(names(), ['Tối', 'Sáng']);
    await auth.logout();
    await settle();
    expect(playlists().value, isEmpty);
  });

  test('a change without a session is refused before it is sent', () async {
    await settle();
    await expectLater(
      repository.create('Mới'),
      throwsKind(ApiErrorKind.unauthorized),
    );
    expect(backend.requests, isEmpty);
  });

  test('an odd answer is an error, not an empty list', () async {
    backend.handlers['getAllPlaylist'] = (_) => json({'status': true});
    await logIn();
    expect(playlists().error, isA<ApiException>());
  });

  test('a new playlist comes first', () async {
    await logIn();
    answer('createPlaylist', _playlist('p3', 'Mới', []), status: 201);
    expect((await repository.create('Mới')).id, 'p3');
    expect(names(), ['Mới', 'Tối', 'Sáng']);
    expect(bodyOf(backend.requests.last), {'email': 'a@b.c', 'name': 'Mới'});
  });

  test('creating is not repeated when the connection drops', () async {
    await logIn();
    backend.handlers['createPlaylist'] = offline;
    await expectLater(
      repository.create('Mới'),
      throwsKind(ApiErrorKind.network),
    );
    expect(backend.calls('createPlaylist'), 1);
    expect(names(), ['Tối', 'Sáng']);
  });

  test('a changed playlist keeps its place', () async {
    await logIn();
    answer('renamePlaylist', _playlist('p1', 'Trưa', []));
    await repository.rename('p1', 'Trưa');
    expect(names(), ['Tối', 'Trưa']);

    answer('addSongToPlaylist', _playlist('p1', 'Trưa', ['7']));
    await repository.addSong('p1', '7');
    expect(playlists().value!.last.songIds, ['7']);

    answer('removeSongFromPlaylist', _playlist('p1', 'Trưa', []));
    await repository.removeSong('p1', '7');
    expect(playlists().value!.last.songIds, isEmpty);
    expect(bodyOf(backend.requests.last), {
      'email': 'a@b.c',
      'id': 'p1',
      'songId': '7',
    });
  });

  group('moving a song', () {
    List<String> order() => playlists().value!.first.songIds;

    setUp(() async {
      backend.handlers['getAllPlaylist'] = (_) => json({
        'status': true,
        'success': [
          _playlist('p2', 'Tối', ['1', '2', '3', '4']),
        ],
      });
      await logIn();
    });

    test('shows at once and names the new place', () async {
      final slow = Completer<ResponseBody>();
      backend.handlers['moveSongInPlaylist'] = (_) => slow.future;
      final moving = repository.moveSong('p2', '1', before: '4');
      expect(order(), ['2', '3', '1', '4']);
      await pumpEventQueue();
      expect(bodyOf(backend.requests.last), {
        'email': 'a@b.c',
        'id': 'p2',
        'songId': '1',
        'to': 2,
      });
      // Added on another device in the meantime.
      slow.complete(
        json({
          'status': true,
          'success': _playlist('p2', 'Tối', ['2', '3', '1', '4', '5']),
        }),
      );
      await moving;
      expect(order(), ['2', '3', '1', '4', '5']);
    });

    test('waits for the move before it, and does not jump back', () async {
      final answers = [Completer<ResponseBody>(), Completer<ResponseBody>()];
      var asked = 0;
      backend.handlers['moveSongInPlaylist'] = (_) => answers[asked++].future;
      ResponseBody answer(List<String> songs) =>
          json({'status': true, 'success': _playlist('p2', 'Tối', songs)});

      final first = repository.moveSong('p2', '1');
      final second = repository.moveSong('p2', '2');
      await pumpEventQueue();
      expect(asked, 1);
      answers[0].complete(answer(['2', '3', '4', '1']));
      await first;
      expect(order(), ['3', '4', '1', '2']);
      await pumpEventQueue();
      expect(asked, 2);
      answers[1].complete(answer(['3', '4', '1', '2']));
      await second;
      expect(order(), ['3', '4', '1', '2']);
    });

    test('goes back to what the server has when that refuses', () async {
      final answers = [Completer<ResponseBody>(), Completer<ResponseBody>()];
      var asked = 0;
      backend.handlers['moveSongInPlaylist'] = (_) => answers[asked++].future;
      final moves = [
        repository.moveSong('p2', '1'),
        repository.moveSong('p2', '2'),
      ];
      expect(order(), ['3', '4', '1', '2']);
      final failures = [
        for (final move in moves)
          expectLater(move, throwsKind(ApiErrorKind.rejected)),
      ];
      await pumpEventQueue();
      for (final answer in answers) {
        answer.complete(json({'status': false, 'success': 'no'}, status: 400));
      }
      await Future.wait(failures);
      expect(order(), ['1', '2', '3', '4']);
    });
  });

  test('a deleted playlist disappears', () async {
    await logIn();
    backend.handlers['deletePlaylist'] = (_) => json({'status': true});
    await repository.delete('p2');
    expect(names(), ['Sáng']);
  });

  test('a refused change leaves the list alone', () async {
    await logIn();
    answer('renamePlaylist', 'no', status: 500);
    await expectLater(
      repository.rename('p1', 'x'),
      throwsKind(ApiErrorKind.server),
    );
    expect(names(), ['Tối', 'Sáng']);
  });

  test('a playlist deleted elsewhere makes the list load again', () async {
    await logIn();
    answer('addSongToPlaylist', 'not found', status: 404);
    await expectLater(
      repository.addSong('p1', '7'),
      throwsKind(ApiErrorKind.notFound),
    );
    await settle();
    expect(backend.calls('getAllPlaylist'), 2);
  });

  test('an answer after logout is not shown to the next user', () async {
    await logIn();
    final slow = Completer<ResponseBody>();
    backend.handlers['createPlaylist'] = (_) => slow.future;
    final creating = repository.create('Mới');
    await pumpEventQueue();
    await auth.logout();
    slow.complete(
      json({'status': true, 'success': _playlist('p3', 'Mới', [])}),
    );
    await creating;
    await settle();
    expect(playlists().value, isEmpty);
  });
}
