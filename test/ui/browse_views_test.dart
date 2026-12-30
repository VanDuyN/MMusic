import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/utils/messages.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/player_deck.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/home/view/home_view.dart';
import 'package:mmusic/ui/features/home/widgets/home_cards.dart';
import 'package:mmusic/ui/features/library/view/library_view.dart';
import 'package:mmusic/ui/features/player/view/player_view.dart';
import 'package:mmusic/ui/features/search/view/search_view.dart';
import 'package:mmusic/ui/features/search/view_model/search_view_model.dart';
import 'package:mmusic/ui/features/settings/view/settings_view.dart';
import 'package:mmusic/ui/features/shell/view/main_tabs.dart';
import 'package:mmusic/ui/features/songs/view/song_list_view.dart';

import '../support/fake_backend.dart';
import '../support/logged_in_backend.dart';
import '../support/pump_app.dart';
import '../support/sample_catalogue.dart';

void main() {
  Future<TestApp> open(
    WidgetTester tester,
    Widget view, {
    Map<String, Handler> overrides = const {},
    String? token,
  }) async {
    final app = TestApp(
      FakeBackend({...catalogueHandlers(), ...overrides}),
      token: token,
    );
    await app.open(tester, view);
    await tester.pumpAndSettle();
    return app;
  }

  group('home', () {
    testWidgets('greets by name only who is logged in', (tester) async {
      await open(tester, const HomeView());
      expect(find.text('MMusic'), findsOneWidget);
      expect(find.text('Chào mừng quay trở lại'), findsNothing);

      final app = TestApp(
        FakeBackend({...catalogueHandlers(), ...loggedInHandlers()}),
        token: fakeToken('a@b.c'),
      );
      await tester.runAsync(app.auth.restore);
      await tester.pumpWidget(const SizedBox());
      await app.open(tester, const HomeView());
      await settleAnswers(tester);
      expect(find.text('Chào mừng quay trở lại'), findsOneWidget);
      expect(find.text('Người Dùng'), findsOneWidget);
    });

    testWidgets('the albums come where their places were', (tester) async {
      final answer = Completer<void>();
      final handlers = catalogueHandlers();
      final app = TestApp(
        FakeBackend({
          for (final MapEntry(:key, :value) in handlers.entries)
            key: (request) async {
              await answer.future;
              return value(request);
            },
        }),
      );
      await app.open(tester, const HomeView());
      await tester.pumpAndSettle();
      final place = tester.getRect(find.byType(SkeletonBlock).first);

      answer.complete();
      await settleAnswers(tester);
      expect(find.byType(SkeletonBlock), findsNothing);
      final card = find.byType(AlbumCard).first;
      expect(
        tester.getRect(
          find.descendant(of: card, matching: find.byType(InkWell)),
        ),
        place,
      );
    });

    testWidgets('shows every section', (tester) async {
      await open(tester, const HomeView());

      for (final text in [
        'Album Mùa Hè',
        'Nhạc Trẻ',
        'Có Chàng Trai',
        'Bích Phương',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
    });

    testWidgets('a song starts playing and opens the player', (tester) async {
      final app = await open(tester, const HomeView());
      await tester.tap(find.text('Đêm Trăng'));
      await tester.pumpAndSettle();

      expect(find.byType(PlayerView), findsOneWidget);
      expect(app.player.ids, ['s1', 's2', 's3']);
      expect(app.songHandler.mediaItem.value?.id, 's2');
    });

    testWidgets('plays the songs suggested to who is logged in', (
      tester,
    ) async {
      final app = TestApp(
        FakeBackend(loggedInHandlers()),
        token: fakeToken('a@b.c'),
      );
      // Before the screen opens, so that all it asks for runs in test time.
      await tester.runAsync(app.auth.restore);
      await app.open(tester, const HomeView());
      await settleAnswers(tester);
      await tester.tap(find.text('Mưa Rào'));
      await tester.pumpAndSettle();
      expect(app.player.ids, ['s3', 's2']);
    });

    testWidgets('an album lists its songs and plays them', (tester) async {
      final app = await open(tester, const HomeView());
      await tester.tap(find.text('Album Mùa Hè'));
      await tester.pumpAndSettle();
      expect(find.text('Tuyển tập'), findsOneWidget);

      await tester.tap(find.text('Mưa Rào').last);
      await tester.pumpAndSettle();
      expect(app.player.ids, ['s1', 's3']);
      expect(app.songHandler.mediaItem.value?.id, 's3');
      final title = tester
          .widgetList<Text>(find.text('Mưa Rào'))
          .where((text) => text.style?.color == AppColors.primary);
      expect(title, hasLength(1));
    });

    testWidgets('an error can be retried', (tester) async {
      var isDown = true;
      final songs = catalogueHandlers()['getAllSong']!;
      await open(
        tester,
        const HomeView(),
        overrides: {
          'getAllSong': (request) =>
              isDown ? json({'status': false}, status: 500) : songs(request),
        },
      );
      expect(find.text('Có Chàng Trai'), findsNothing);

      isDown = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Có Chàng Trai'), findsOneWidget);
    });

    testWidgets('pulling down asks the server again', (tester) async {
      final app = await open(tester, const HomeView());
      await tester.fling(
        find.text('Album nghe nhiều'),
        const Offset(0, 600),
        1000,
      );
      await tester.pumpAndSettle();
      expect(app.backend.calls('getAllSong'), 2);
    });

    testWidgets('an empty catalogue says so', (tester) async {
      await open(
        tester,
        const HomeView(),
        overrides: {
          for (final path in [
            'getAllArist',
            'getAllCategory',
            'getAllAlbum',
            'getAllSong',
          ])
            path: (_) => json({'status': true, 'success': <Object>[]}),
        },
      );
      expect(find.text('Chưa có bài hát nào'), findsOneWidget);
    });
  });

  group('search', () {
    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump(SearchViewModel.typingPause);
      await settleAnswers(tester);
    }

    Map<String, dynamic> song(int number) => {
      '_id': 'n$number',
      'name': 'Number $number',
      'idAtrist': ['a1'],
      'idCastegory': ['c1'],
      'song': 'audio/$number.mp3',
      'image': '',
      'lirics': '',
    };

    /// Answers searches with [answer]; the full list stays the usual one.
    Handler searches(Handler answer) =>
        (request) => request.uri.queryParameters.containsKey('q')
        ? answer(request)
        : catalogueHandlers()['getAllSong']!(request);

    testWidgets('loads more songs only when the list is scrolled', (
      tester,
    ) async {
      final songs = [for (var i = 0; i < 70; i++) song(i)];
      final offsets = <String?>[];
      await open(
        tester,
        const SearchView(),
        overrides: {
          'getAllSong': searches((request) {
            offsets.add(request.uri.queryParameters['offset']);
            return songsPage(request, songs);
          }),
        },
      );
      await type(tester, 'number');
      expect(offsets, ['0']);

      for (var i = 0; i < 12; i++) {
        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -1500),
        );
        await settleAnswers(tester);
      }
      expect(offsets, ['0', '30', '60']);
      expect(find.text('Number 69'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('a search that fails can be retried', (tester) async {
      var isDown = true;
      await open(
        tester,
        const SearchView(),
        overrides: {
          'getAllSong': searches(
            (request) => isDown
                ? json({'status': false, 'success': 'No'}, status: 400)
                : songsPage(request, [song(1)]),
          ),
        },
      );
      await type(tester, 'number');
      expect(find.text('Không tìm thấy kết quả nào'), findsNothing);

      isDown = false;
      await tester.tap(find.text('Thử lại'));
      await settleAnswers(tester);
      expect(find.text('Number 1'), findsOneWidget);
    });

    testWidgets('without the server it shows what is saved, and says so', (
      tester,
    ) async {
      await open(
        tester,
        const SearchView(),
        overrides: {'getAllSong': searches(offline)},
      );
      await type(tester, 'dem');
      expect(find.text('Đêm Trăng'), findsOneWidget);
      expect(find.textContaining('danh mục đã lưu'), findsOneWidget);

      await type(tester, 'zzz');
      expect(find.text('Không tìm thấy kết quả nào'), findsOneWidget);
    });

    testWidgets('a long list of artists is cut until all are asked for', (
      tester,
    ) async {
      await open(
        tester,
        const SearchView(),
        overrides: {
          'getAllArist': (_) => json({
            'status': true,
            'success': [
              for (var i = 0; i < 6; i++)
                {'_id': 'x$i', 'name': 'Singer $i', 'title': '', 'image': ''},
            ],
          }),
        },
      );
      await type(tester, 'singer');
      expect(find.text('Singer 5'), findsNothing);
      await tester.tap(find.text('Xem tất cả (6)'));
      await tester.pumpAndSettle();
      expect(find.text('Singer 5'), findsOneWidget);
    });

    testWidgets('finds songs without accents', (tester) async {
      await open(tester, const SearchView());
      expect(find.text('Nhạc Trẻ'), findsOneWidget);

      await type(tester, 'co chang');
      expect(find.text('Có Chàng Trai'), findsOneWidget);
      expect(find.text('Đêm Trăng'), findsNothing);
      expect(find.text('Nhạc Trẻ'), findsNothing);
    });

    testWidgets('finds songs by their artist', (tester) async {
      await open(tester, const SearchView());
      await type(tester, 'hoang dung');

      expect(find.text('Có Chàng Trai'), findsOneWidget);
      expect(find.text('Mưa Rào'), findsOneWidget);
      expect(find.text('Album Mùa Hè'), findsOneWidget);
      expect(find.text('Đêm Trăng'), findsNothing);
    });

    testWidgets('plays the song that is tapped, within what was found', (
      tester,
    ) async {
      final app = await open(tester, const SearchView());
      await type(tester, 'hoang dung');
      await tester.tap(find.text('Mưa Rào'));
      await tester.pumpAndSettle();

      expect(app.player.ids, ['s1', 's3']);
      expect(app.songHandler.mediaItem.value?.id, 's3');
    });

    for (final (query, name) in [
      ('bich', 'Bích Phương'),
      ('mua he', 'Album Mùa Hè'),
      ('nhac tre', 'Nhạc Trẻ'),
    ]) {
      testWidgets('finds $name and opens its songs', (tester) async {
        await open(tester, const SearchView());
        await type(tester, query);
        await tester.tap(find.text(name).first);
        await tester.pumpAndSettle();

        expect(find.byType(SearchView), findsNothing);
        expect(find.byType(SongListView), findsOneWidget);
        expect(find.byType(SongTile), findsWidgets);
      });
    }

    testWidgets('clearing the field brings the categories back', (
      tester,
    ) async {
      await open(tester, const SearchView());
      await type(tester, 'zzz');
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();
      expect(find.text('Nhạc Trẻ'), findsOneWidget);
    });

    testWidgets('says when nothing matches', (tester) async {
      await open(tester, const SearchView());
      await type(tester, 'zzz');
      expect(find.text('Không tìm thấy kết quả nào'), findsOneWidget);
    });
  });

  group('library', () {
    testWidgets('lists what was played, and settings clear it', (tester) async {
      final app = await open(tester, const LibraryView());
      expect(find.text('Bài hát bạn nghe sẽ hiện ở đây'), findsOneWidget);

      app.history
        ..add('s1')
        ..add('unknown')
        ..add('s2');
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Đêm Trăng')).dy,
        lessThan(tester.getTopLeft(find.text('Có Chàng Trai')).dy),
      );

      await tester.pumpWidget(app.wrap(const SettingsView()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xoá lịch sử nghe'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xoá'));
      await tester.pumpAndSettle();
      expect(app.historyIds, isEmpty);
    });

    testWidgets('settings tell whose history is cleared', (tester) async {
      final app = await open(
        tester,
        const SettingsView(),
        overrides: loggedInHandlers(),
        token: fakeToken('a@b.c'),
      );
      expect(find.textContaining('chỉ lưu trên máy này'), findsOneWidget);
      await tester.runAsync(app.auth.restore);
      app.history.add('s1');
      await settleAnswers(tester);
      expect(
        find.text('1 bài hát, dùng chung trên các máy của bạn'),
        findsOneWidget,
      );
      await tester.tap(find.text('Xoá lịch sử nghe'));
      await tester.pumpAndSettle();
      expect(find.textContaining('mọi máy dùng tài khoản'), findsOneWidget);
    });

    testWidgets('has all artists and albums', (tester) async {
      await open(tester, const LibraryView());
      await tester.tap(find.text('Nghệ sĩ'));
      await tester.pumpAndSettle();
      expect(find.text('Hoàng Dũng'), findsOneWidget);

      await tester.tap(find.widgetWithText(Tab, 'Album'));
      await tester.pumpAndSettle();
      expect(find.text('Album Mùa Hè'), findsOneWidget);
      expect(find.text('2 bài hát'), findsOneWidget);
    });
  });

  group('player', () {
    Future<TestApp> play(WidgetTester tester, Widget view) async {
      final app = await open(tester, view);
      final songs = await tester.runAsync(app.catalog.songs);
      await app.songHandler.playSongs(songs!);
      await tester.pumpAndSettle();
      return app;
    }

    testWidgets('the deck is hidden until something plays', (tester) async {
      await open(tester, const Scaffold(body: PlayerDeck()));
      expect(find.byType(ListTile), findsNothing);
    });

    testWidgets('a notice leaves the deck free', (tester) async {
      await play(tester, const MainTabs());
      showNotice(tester.element(find.byType(HomeView)), 'Đã thêm');
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(find.text('Đã thêm')).dy,
        lessThan(tester.getTopLeft(find.byType(PlayerDeck)).dy),
      );
    });

    testWidgets('follows the queue', (tester) async {
      await play(tester, const PlayerView());
      expect(find.text('Lời của bài một'), findsOneWidget);

      await tester.tap(find.byTooltip('Bài tiếp theo'));
      await tester.pumpAndSettle();
      expect(find.text('Đêm Trăng'), findsWidgets);
      expect(find.text('Bài hát này chưa có lời'), findsOneWidget);
    });

    testWidgets('tells a screen reader the position and the song', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final app = await play(tester, const PlayerView());
      app.player.setDuration(const Duration(minutes: 3, seconds: 20));
      await app.player.seek(const Duration(seconds: 65));
      await tester.pumpAndSettle();

      final bar = find.bySemanticsLabel('Vị trí phát');
      expect(
        tester.getSemantics(bar),
        isSemantics(
          isSlider: true,
          value: '1:05 trên 3:20',
          increasedValue: '1:15 trên 3:20',
          decreasedValue: '0:55 trên 3:20',
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      tester.semantics.increase(find.semantics.byLabel('Vị trí phát'));
      await tester.pumpAndSettle();
      expect(app.player.position, const Duration(seconds: 75));
      semantics.dispose();
    });

    testWidgets('a screen reader hears which song is current', (tester) async {
      final semantics = tester.ensureSemantics();
      await play(tester, const HomeView());
      await tester.tap(find.text('Album Mùa Hè'));
      await tester.pumpAndSettle();

      Object row(String name) => tester.getSemantics(
        find.descendant(
          of: find.widgetWithText(SongTile, name),
          matching: find.text(name),
        ),
      );
      expect(row('Có Chàng Trai'), isSemantics(isSelected: true));
      expect(row('Mưa Rào'), isSemantics(isSelected: false));
      semantics.dispose();
    });

    testWidgets('pauses, repeats and shuffles', (tester) async {
      final app = await play(tester, const PlayerView());

      await tester.tap(find.byTooltip('Tạm dừng'));
      await tester.pumpAndSettle();
      expect(app.player.playing, isFalse);

      await tester.tap(find.byTooltip('Lặp lại: tắt'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Lặp lại: tất cả'), findsOneWidget);

      await tester.tap(find.byTooltip('Phát ngẫu nhiên: tắt'));
      await tester.pumpAndSettle();
      expect(app.player.shuffleModeEnabled, isTrue);
    });

    testWidgets('says when a song cannot be played', (tester) async {
      final app = await open(tester, const Scaffold());
      final songs = await tester.runAsync(app.catalog.songs);
      await app.songHandler.playSongs([songs!.first]);
      app.player.emitError();
      await tester.pumpAndSettle();
      expect(find.text('Không phát được bài hát này.'), findsOneWidget);
    });
  });

  testWidgets('without the server, the saved catalogue shows', (tester) async {
    final app = TestApp(FakeBackend({}));
    // What an earlier run of the app has left behind.
    await tester.runAsync(() async {
      final online = FakeBackend(catalogueHandlers());
      await CatalogRepository(online.api, app.cache).all();
    });
    for (final path in catalogueHandlers().keys) {
      app.backend.handlers[path] = offline;
    }
    await app.open(tester, const MainTabs());
    await tester.pumpAndSettle();
    expect(find.text('Album Mùa Hè'), findsWidgets);
    expect(find.textContaining('Đang hiện danh mục đã lưu'), findsOneWidget);
  });
}
