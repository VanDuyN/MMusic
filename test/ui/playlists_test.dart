import 'package:dio/dio.dart' show RequestOptions, ResponseBody;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/auth/view/login_view.dart';
import 'package:mmusic/ui/features/library/view/library_view.dart';
import 'package:mmusic/ui/features/playlists/view/playlists_view.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';
import '../support/sample_catalogue.dart';

const _email = 'an@example.com';
const _song = Song(id: 's2', name: 'Đêm Trăng', audio: 'audio/s2.mp3');

/// Playlists that remember what was done to them, like the server's.
class _Playlists {
  final items = <Map<String, dynamic>>[
    {
      '_id': 'p1',
      'name': 'Chạy bộ',
      'songs': ['s3', 's1'],
    },
  ];

  Map<String, Handler> get handlers => {
    'getAllPlaylist': (_) => json({'status': true, 'success': items}),
    'createPlaylist': (request) {
      final made = {
        '_id': 'p${items.length + 1}',
        'name': bodyOf(request)['name'],
        'songs': <String>[],
      };
      items.insert(0, made);
      return json({'status': true, 'success': made}, status: 201);
    },
    'renamePlaylist': (request) =>
        _change(request.data, (p, body) => p['name'] = body['name']),
    'addSongToPlaylist': (request) => _change(
      request.data,
      (p, body) => (p['songs'] as List).add(body['songId']),
    ),
    'removeSongFromPlaylist': (request) => _change(
      request.data,
      (p, body) => (p['songs'] as List).remove(body['songId']),
    ),
    'moveSongInPlaylist': (request) => _change(request.data, (p, body) {
      final songs = p['songs'] as List..remove(body['songId']);
      songs.insert(body['to'] as int, body['songId']);
    }),
    'deletePlaylist': (request) {
      items.removeWhere((p) => p['_id'] == bodyOf(request)['id']);
      return json({'status': true});
    },
  };

  ResponseBody _change(
    Object? data,
    void Function(Map<String, dynamic> playlist, Map<String, dynamic> body)
    change,
  ) {
    final body = data! as Map<String, dynamic>;
    final playlist = items.firstWhere((p) => p['_id'] == body['id']);
    change(playlist, body);
    return json({'status': true, 'success': playlist});
  }
}

void main() {
  Future<TestApp> open(
    WidgetTester tester,
    Widget view, {
    bool isLoggedIn = true,
    Map<String, Handler> handlers = const {},
  }) async {
    final app = TestApp(
      FakeBackend({
        ...catalogueHandlers(),
        'getDataUser': (_) => json({
          'status': true,
          'data': {'email': _email, 'name': 'An', 'image': ''},
        }),
        'getAllFavourite': (_) => json({'status': true, 'success': <Object>[]}),
        ..._Playlists().handlers,
        ...handlers,
      }),
      token: isLoggedIn ? fakeToken(_email) : null,
    );
    if (isLoggedIn) await tester.runAsync(app.auth.restore);
    await app.open(tester, view);
    await settleAnswers(tester);
    return app;
  }

  Future<TestApp> openPlaylist(
    WidgetTester tester, {
    Map<String, Handler> handlers = const {},
  }) async {
    final app = await open(tester, const PlaylistsView(), handlers: handlers);
    await tapAndSettle(tester, find.text('Chạy bộ'));
    return app;
  }

  testWidgets('the library leads to the playlists', (tester) async {
    await open(tester, const Scaffold(body: LibraryView()));
    await tapAndSettle(tester, find.text('Danh sách phát'));
    expect(find.byType(PlaylistsView), findsOneWidget);
    expect(find.text('2 bài hát'), findsOneWidget);
  });

  testWidgets('a playlist is made', (tester) async {
    await open(tester, const PlaylistsView());
    await tapAndSettle(tester, find.byTooltip('Tạo danh sách phát'));
    await tapAndSettle(tester, find.text('Lưu'));
    expect(find.text('Vui lòng nhập tên danh sách phát'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Học bài');
    await tapAndSettle(tester, find.text('Lưu'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Học bài'), findsOneWidget);
    expect(find.text('0 bài hát'), findsOneWidget);
  });

  testWidgets('the limit of playlists is explained', (tester) async {
    await open(
      tester,
      const PlaylistsView(),
      handlers: {'createPlaylist': (_) => json({}, status: 409)},
    );
    await tapAndSettle(tester, find.byTooltip('Tạo danh sách phát'));
    await tester.enterText(find.byType(TextFormField), 'Học bài');
    await tapAndSettle(tester, find.text('Lưu'));
    expect(find.text('Bạn đã có tối đa số danh sách phát.'), findsOneWidget);
  });

  testWidgets('a playlist plays in its own order', (tester) async {
    final app = await openPlaylist(tester);
    expect(find.byType(SongTile), findsNWidgets(2));
    await tapAndSettle(tester, find.text('Có Chàng Trai'));
    expect(app.player.ids, ['s3', 's1']);
    expect(app.songHandler.mediaItem.value?.id, 's1');
  });

  testWidgets('pulling down brings in a song that is new on the server', (
    tester,
  ) async {
    final app = await openPlaylist(tester);
    Future<void> pullDown() async {
      await tester.fling(find.text('Mưa Rào'), const Offset(0, 600), 1000);
      await tester.pumpAndSettle();
      await settleAnswers(tester);
    }

    await pullDown();
    expect(app.backend.calls('getAllSong'), 1);

    app.backend.handlers['getAllPlaylist'] = (_) => json({
      'status': true,
      'success': [
        {
          '_id': 'p1',
          'name': 'Chạy bộ',
          'songs': ['s3', 's4'],
        },
      ],
    });
    app.backend.handlers['getAllSong'] = (_) => json({
      'status': true,
      'success': [
        for (final (id, name) in [('s3', 'Mưa Rào'), ('s4', 'Nắng Mới')])
          {
            '_id': id,
            'name': name,
            'idAtrist': ['a1'],
            'idCastegory': ['c1'],
            'song': 'audio/$id.mp3',
          },
      ],
    });
    await pullDown();
    expect(find.text('Nắng Mới'), findsOneWidget);
  });

  Future<void> dragDown(WidgetTester tester, String name) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.text(name)),
    );
    await tester.pump(const Duration(seconds: 1));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 12));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    await settleAnswers(tester);
  }

  testWidgets('a long press moves a song', (tester) async {
    final app = await openPlaylist(tester);
    await dragDown(tester, 'Mưa Rào');

    await tapAndSettle(tester, find.text('Có Chàng Trai'));
    expect(app.player.ids, ['s1', 's3']);
  });

  testWidgets('a song is taken out', (tester) async {
    await openPlaylist(tester);
    await tapAndSettle(tester, find.byTooltip('Bỏ khỏi danh sách phát').first);
    expect(find.text('Mưa Rào'), findsNothing);
    await tapAndSettle(tester, find.byTooltip('Bỏ khỏi danh sách phát').first);
    expect(find.text('Danh sách phát chưa có bài hát nào'), findsOneWidget);
  });

  testWidgets('the buttons of a row are on one axis', (tester) async {
    await openPlaylist(tester);
    expect(
      tester.getCenter(find.byIcon(Icons.more_vert).first).dy,
      tester.getCenter(find.byIcon(Icons.remove_circle_outline).first).dy,
    );
  });

  testWidgets('the place of a song that was taken out closes gradually', (
    tester,
  ) async {
    await openPlaylist(tester);
    final top = tester.getTopLeft(find.byType(SongTile).first).dy;
    final below = tester.getTopLeft(find.byType(SongTile).last).dy;
    await tester.tap(find.byTooltip('Bỏ khỏi danh sách phát').first);
    final places = <double>[];
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 16));
      places.add(tester.getTopLeft(find.byType(SongTile).last).dy);
    }
    expect(places.last, top);
    expect(places.where((it) => it > top && it < below).length, greaterThan(5));

    // The last one too, before the screen for an empty playlist.
    await tester.tap(find.byTooltip('Bỏ khỏi danh sách phát'));
    var closing = 0;
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 16));
      if (find.byType(SizeTransition).evaluate().isEmpty) continue;
      closing++;
      expect(find.byType(EmptyText), findsNothing);
    }
    expect(closing, greaterThan(5));
    expect(find.byType(EmptyText), findsOneWidget);
  });

  testWidgets('a song that was taken out goes back to its place', (
    tester,
  ) async {
    await openPlaylist(tester);
    await tapAndSettle(tester, find.byTooltip('Bỏ khỏi danh sách phát').first);
    // Also from another screen.
    await tapAndSettle(tester, find.byTooltip('Quay lại'));
    await tapAndSettle(tester, find.text('Hoàn tác'));
    await tapAndSettle(tester, find.text('Chạy bộ'));
    expect(
      tester
          .widgetList<SongTile>(find.byType(SongTile))
          .map((tile) => tile.song.id),
      ['s3', 's1'],
    );
  });

  testWidgets('an empty playlist says how to fill it', (tester) async {
    await openPlaylist(tester);
    await tapAndSettle(tester, find.byTooltip('Bỏ khỏi danh sách phát').first);
    await tapAndSettle(tester, find.byTooltip('Bỏ khỏi danh sách phát').first);
    expect(find.textContaining('Thêm vào danh sách phát'), findsOneWidget);
  });

  testWidgets('a whole playlist is played', (tester) async {
    final app = await openPlaylist(tester);
    await tapAndSettle(tester, find.text('Phát tất cả'));
    expect(app.player.ids, ['s3', 's1']);
    expect(app.songHandler.mediaItem.value?.id, 's3');
  });

  testWidgets('a playlist is renamed', (tester) async {
    await openPlaylist(tester);
    await tapAndSettle(tester, find.byTooltip('Đổi tên danh sách phát'));
    await tester.enterText(find.byType(TextFormField), 'Đi bộ');
    await tapAndSettle(tester, find.text('Lưu'));
    expect(find.text('Đi bộ'), findsOneWidget);
  });

  testWidgets('a playlist is deleted only after asking', (tester) async {
    await openPlaylist(tester);
    await tapAndSettle(tester, find.byTooltip('Xoá danh sách phát'));
    await tapAndSettle(tester, find.text('Huỷ'));
    expect(find.byType(SongTile), findsNWidgets(2));

    await tapAndSettle(tester, find.byTooltip('Xoá danh sách phát'));
    await tapAndSettle(tester, find.widgetWithText(TextButton, 'Xoá'));
    expect(find.byType(PlaylistsView), findsOneWidget);
    expect(find.text('Bạn chưa có danh sách phát nào'), findsOneWidget);
  });

  group('when the server refuses', () {
    ResponseBody refuse(RequestOptions _) =>
        json({'status': false, 'success': 'No'}, status: 500);
    final failed = find.byType(SnackBar);

    testWidgets('a playlist stays that could not be deleted', (tester) async {
      await openPlaylist(tester, handlers: {'deletePlaylist': refuse});
      await tapAndSettle(tester, find.byTooltip('Xoá danh sách phát'));
      await tapAndSettle(tester, find.widgetWithText(TextButton, 'Xoá'));
      expect(failed, findsOneWidget);
      expect(find.byType(SongTile), findsNWidgets(2));
    });

    testWidgets('a song stays that could not be taken out', (tester) async {
      await openPlaylist(tester, handlers: {'removeSongFromPlaylist': refuse});
      await tapAndSettle(
        tester,
        find.byTooltip('Bỏ khỏi danh sách phát').first,
      );
      expect(failed, findsOneWidget);
      expect(find.text('Mưa Rào'), findsOneWidget);
    });

    testWidgets('a moved song goes back to its place', (tester) async {
      await openPlaylist(tester, handlers: {'moveSongInPlaylist': refuse});
      await dragDown(tester, 'Mưa Rào');
      expect(failed, findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Mưa Rào')).dy,
        lessThan(tester.getTopLeft(find.text('Có Chàng Trai')).dy),
      );
    });
  });

  group('the menu of a song', () {
    Future<TestApp> openPicker(
      WidgetTester tester, {
      bool isLoggedIn = true,
      Map<String, Handler> handlers = const {},
    }) async {
      final app = await open(
        tester,
        Scaffold(
          body: SongTile(song: _song, onTap: () {}),
        ),
        isLoggedIn: isLoggedIn,
        handlers: handlers,
      );
      await tapAndSettle(tester, find.byTooltip('Tùy chọn'));
      await tapAndSettle(tester, find.text('Thêm vào danh sách phát'));
      return app;
    }

    testWidgets('adds it to a playlist', (tester) async {
      final app = await openPicker(tester);
      await tapAndSettle(tester, find.text('Chạy bộ'));
      expect(bodyOf(app.backend.requests.last), {
        'email': _email,
        'id': 'p1',
        'songId': 's2',
      });
      expect(find.text('Đã thêm vào Chạy bộ'), findsOneWidget);
    });

    testWidgets('makes a playlist for it', (tester) async {
      await openPicker(tester);
      await tapAndSettle(tester, find.text('Tạo danh sách phát'));
      await tester.enterText(find.byType(TextFormField), 'Học bài');
      await tapAndSettle(tester, find.text('Lưu'));
      expect(find.text('Đã thêm vào Học bài'), findsOneWidget);
    });

    testWidgets('says when the playlist is full', (tester) async {
      await openPicker(
        tester,
        handlers: {'addSongToPlaylist': (_) => json({}, status: 409)},
      );
      await tapAndSettle(tester, find.text('Chạy bộ'));
      expect(find.text('Danh sách phát này đã đầy.'), findsOneWidget);
    });

    testWidgets('leads to the login screen first', (tester) async {
      await openPicker(tester, isLoggedIn: false);
      expect(find.byType(LoginView), findsOneWidget);
    });
  });
}
