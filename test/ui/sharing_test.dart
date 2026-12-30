import 'package:dio/dio.dart' show ResponseBody;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/config/app_config.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/services/share_sheet.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/playlists/view/playlist_view.dart';
import 'package:mmusic/ui/features/playlists/view/shared_playlist_view.dart';
import 'package:mmusic/ui/features/songs/view/song_list_view.dart';

import '../support/fake_backend.dart';
import '../support/logged_in_backend.dart';
import '../support/pump_app.dart';
import '../support/sample_catalogue.dart';

const _song = Song(id: 's2', name: 'Đêm Trăng', audio: 'audio/s2.mp3');

/// The pages of the backend that links open.
final _pages = '${AppConfig.apiBaseUrl}s';

Map<String, Object?> _playlist(String? shareCode) => {
  '_id': 'p1',
  'name': 'Chạy bộ',
  'songs': ['s3', 's1'],
  'shareCode': shareCode,
};

ResponseBody _success(Object value) => json({'status': true, 'success': value});

ResponseBody _failure(int status) =>
    json({'status': false, 'success': 'No'}, status: status);

void main() {
  /// What the phone does when a link with the app's own scheme is tapped.
  Future<void> openLink(WidgetTester tester, String link) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.navigation.name,
      const JSONMethodCodec().encodeMethodCall(
        MethodCall('pushRouteInformation', {'location': link, 'state': null}),
      ),
      (_) {},
    );
    await settleAnswers(tester);
  }

  group('the menu of a song', () {
    Future<TestApp> share(WidgetTester tester, {bool hasSheet = true}) async {
      final app = TestApp(FakeBackend(catalogueHandlers()));
      app.shareSheet.works = hasSheet;
      await app.open(
        tester,
        Scaffold(
          body: SongTile(song: _song, onTap: () {}),
        ),
      );
      await tapAndSettle(tester, find.byTooltip('Tùy chọn'));
      await tapAndSettle(tester, find.text('Chia sẻ bài hát'));
      return app;
    }

    testWidgets('sends a link, without an account', (tester) async {
      final app = await share(tester);
      expect(app.shareSheet.sent, ['Đêm Trăng\n$_pages/songs/s2']);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('says that the link was copied instead', (tester) async {
      await share(tester, hasSheet: false);
      expect(find.text('Đã sao chép liên kết.'), findsOneWidget);
    });
  });

  group('a playlist', () {
    Future<TestApp> openMenu(
      WidgetTester tester, {
      String? shareCode,
      Map<String, Handler> handlers = const {},
    }) async {
      final app = TestApp(
        FakeBackend({
          ...loggedInHandlers(),
          'getAllPlaylist': (_) => _success([_playlist(shareCode)]),
          'sharePlaylist': (_) => _success(_playlist('new-code')),
          'stopSharingPlaylist': (_) => _success(_playlist(null)),
          ...handlers,
        }),
        token: fakeToken('an@example.com'),
      );
      await tester.runAsync(app.auth.restore);
      await app.open(tester, const PlaylistView(id: 'p1'));
      await settleAnswers(tester);
      await tapAndSettle(tester, find.byTooltip('Chia sẻ danh sách phát'));
      return app;
    }

    testWidgets('is shared once its owner sends a link', (tester) async {
      final app = await openMenu(tester);
      expect(find.textContaining('Ai có liên kết'), findsOneWidget);
      expect(find.text('Ngừng chia sẻ'), findsNothing);
      expect(app.backend.calls('sharePlaylist'), 0);

      await tapAndSettle(tester, find.text('Gửi liên kết'));
      expect(app.shareSheet.sent, ['Chạy bộ\n$_pages/playlists/new-code']);

      // It is known to be shared now, so the same link is sent again.
      await tapAndSettle(tester, find.byTooltip('Chia sẻ danh sách phát'));
      await tapAndSettle(tester, find.text('Gửi liên kết'));
      expect(app.shareSheet.sent, hasLength(2));
      expect(app.backend.calls('sharePlaylist'), 1);
    });

    testWidgets('is private again when sharing stops', (tester) async {
      final app = await openMenu(tester, shareCode: 'old-code');
      await tapAndSettle(tester, find.text('Ngừng chia sẻ'));
      expect(app.backend.calls('stopSharingPlaylist'), 1);
      expect(find.text('Đã ngừng chia sẻ danh sách phát.'), findsOneWidget);

      await tapAndSettle(tester, find.byTooltip('Chia sẻ danh sách phát'));
      expect(find.text('Ngừng chia sẻ'), findsNothing);
    });

    for (final (name, answer) in [
      ('refuses', () => _failure(500)),
      ('gives no code', () => _success(_playlist(null))),
    ]) {
      testWidgets('sends nothing when the server $name', (tester) async {
        final app = await openMenu(
          tester,
          handlers: {'sharePlaylist': (_) => answer()},
        );
        await tapAndSettle(tester, find.text('Gửi liên kết'));
        expect(app.shareSheet.sent, isEmpty);
        expect(find.byType(SnackBar), findsOneWidget);
      });
    }
  });

  group('a link', () {
    Future<TestApp> start(
      WidgetTester tester, [
      ResponseBody Function()? sharedPlaylist,
    ]) async {
      final app = TestApp(
        FakeBackend({
          ...catalogueHandlers(),
          if (sharedPlaylist != null)
            'getSharedPlaylist': (_) => sharedPlaylist(),
        }),
      );
      await app.open(tester, const Scaffold(body: Text('home')));
      return app;
    }

    testWidgets('to a song opens it, and does not play by itself', (
      tester,
    ) async {
      final app = await start(tester);
      await openLink(tester, 'mmusic://open/songs/s2');
      expect(find.byType(SongListView), findsOneWidget);
      // Above the list and in it.
      expect(find.text('Đêm Trăng'), findsNWidgets(2));
      expect(app.player.ids, isEmpty);

      await tapAndSettle(tester, find.byType(SongTile));
      expect(app.player.ids, ['s2']);
    });

    testWidgets('to a song that is gone says so', (tester) async {
      await start(tester);
      await openLink(tester, 'mmusic://open/songs/gone');
      expect(find.byType(SongTile), findsNothing);
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('to a playlist opens it without an account', (tester) async {
      final app = await start(
        tester,
        () => _success({
          'name': 'Chạy bộ',
          'songs': ['s3', 'gone', 's1'],
        }),
      );
      await openLink(tester, 'mmusic://open/shared/a-code');
      expect(find.byType(SharedPlaylistView), findsOneWidget);
      final asked = app.backend.requests.where(
        (request) => request.uri.path == '/getSharedPlaylist',
      );
      expect(bodyOf(asked.single), {'code': 'a-code'});
      expect(find.text('Chạy bộ'), findsOneWidget);
      expect(find.byType(SongTile), findsNWidgets(2));

      await tapAndSettle(tester, find.text('Có Chàng Trai'));
      expect(app.player.ids, ['s3', 's1']);

      await tapAndSettle(tester, find.byTooltip('Quay lại'));
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('to a playlist without songs says so', (tester) async {
      await start(
        tester,
        () => _success({'name': 'Chạy bộ', 'songs': <Object>[]}),
      );
      await openLink(tester, 'mmusic://open/shared/a-code');
      expect(find.text('Danh sách phát chưa có bài hát nào'), findsOneWidget);
    });

    testWidgets('that was taken back says so', (tester) async {
      await start(tester, () => _failure(404));
      await openLink(tester, 'mmusic://open/shared/a-code');
      expect(
        find.text('Danh sách phát này không còn được chia sẻ'),
        findsOneWidget,
      );
      expect(find.text('Thử lại'), findsNothing);
    });

    testWidgets('can be tried again when the server fails', (tester) async {
      var isDown = true;
      await start(
        tester,
        () => isDown
            ? _failure(500)
            : _success({
                'name': 'Chạy bộ',
                'songs': ['s1'],
              }),
      );
      await openLink(tester, 'mmusic://open/shared/a-code');
      isDown = false;
      await tapAndSettle(tester, find.text('Thử lại'));
      expect(find.text('Có Chàng Trai'), findsOneWidget);
    });

    testWidgets('to anywhere else leads home', (tester) async {
      await start(tester);
      await openLink(tester, 'mmusic://open/nowhere');
      expect(find.text('home'), findsOneWidget);
    });
  });

  testWidgets('a link is copied when there is no share sheet', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    final opened = <String?>[];
    final works = ShareSheet((params) async => opened.add(params.text));
    expect(await works.send('a link'), isTrue);
    expect(opened, ['a link']);
    expect(copied, isNull);

    final fails = ShareSheet((_) async => throw MissingPluginException());
    expect(await fails.send('a link'), isFalse);
    expect(copied, 'a link');
  });
}
