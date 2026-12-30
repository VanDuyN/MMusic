import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/app_motion.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/favourite_button.dart';
import 'package:mmusic/ui/core/widgets/loader_view.dart';
import 'package:mmusic/ui/core/widgets/motion.dart';
import 'package:mmusic/ui/core/widgets/page_scaffold.dart';
import 'package:mmusic/ui/core/widgets/player_cover.dart';
import 'package:mmusic/ui/core/widgets/player_deck.dart';
import 'package:mmusic/ui/core/widgets/removable_list.dart';
import 'package:mmusic/ui/core/widgets/song_progress.dart';
import 'package:mmusic/ui/features/home/widgets/home_cards.dart';
import 'package:mmusic/ui/features/player/view/player_view.dart';
import 'package:mmusic/ui/features/shell/view/main_tabs.dart';

import '../support/fake_backend.dart';
import '../support/no_pictures.dart';
import '../support/pump_app.dart';
import '../support/sample_catalogue.dart';

const songs = [
  Song(id: '1', name: 'Bài 1', audio: 'audio/x.mp3', artistName: 'An'),
  Song(id: '2', name: 'Bài 2', audio: 'audio/x.mp3', artistName: 'An'),
];

void turnAnimationsOff(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  const halfway = Duration(milliseconds: 60);

  group('the deck', () {
    const view = Scaffold(
      body: Align(alignment: Alignment.bottomCenter, child: PlayerDeck()),
    );
    final cover = find.byType(ListTile);

    testWidgets('comes up with the first song only', (tester) async {
      final app = TestApp(FakeBackend({}));
      await app.open(tester, view);
      await app.songHandler.playSongs(songs);
      await tester.pump();
      await tester.pump(halfway);
      final height = tester.getBottomLeft(cover).dy;
      await tester.pumpAndSettle();
      final settled = tester.getBottomLeft(cover).dy;
      expect(height, greaterThan(settled));

      await app.songHandler.skipToNext();
      await tester.pump();
      await tester.pump(halfway);
      expect(tester.getBottomLeft(cover).dy, settled);
      // The previous title fades out, but is not read aloud any more.
      expect(find.text('Bài 1'), findsOneWidget);
      expect(find.text('Bài 2'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Bài 1')), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('Bài 1'), findsNothing);
    });

    testWidgets('shows a square cover', (tester) async {
      final app = TestApp(FakeBackend({}));
      await app.songHandler.playSongs(songs);
      await app.open(tester, view);
      expect(tester.getSize(find.byType(Artwork)), const Size.square(56));
    });

    testWidgets('does not move when a screen with it is opened', (
      tester,
    ) async {
      final app = TestApp(FakeBackend({}));
      await app.songHandler.playSongs(songs);
      await app.open(tester, view);
      final first = tester.getTopLeft(cover);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(cover), first);
    });

    testWidgets('is there at once when animations are off', (tester) async {
      turnAnimationsOff(tester);
      final app = TestApp(FakeBackend({}));
      await app.open(tester, view);
      await app.songHandler.playSongs(songs);
      await tester.pump();
      final first = tester.getTopLeft(cover);
      await app.songHandler.skipToNext();
      await tester.pump();
      expect(find.text('Bài 1'), findsNothing);
      expect(find.text('Bài 2'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(cover), first);
    });
  });

  group('between two screens', () {
    final deck = find.byType(SongProgress);

    /// Where the deck is, frame by frame, until nothing moves any more.
    Future<List<double>> watch(WidgetTester tester) async {
      final places = <double>[];
      await tester.pump();
      for (var i = 0; i < 100; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(deck, findsOneWidget, reason: 'frame $i');
        places.add(tester.getBottomLeft(deck).dy);
      }
      expect(tester.hasRunningAnimations, isFalse);
      return places;
    }

    Future<TestApp> openTabs(WidgetTester tester) async {
      final app = TestApp(FakeBackend(catalogueHandlers()));
      await app.open(tester, const MainTabs());
      await settleAnswers(tester);
      await app.songHandler.playSongs(songs);
      await tester.pumpAndSettle();
      return app;
    }

    testWidgets('there is one deck, on its way to its new place', (
      tester,
    ) async {
      await openTabs(tester);
      final above = tester.getBottomLeft(deck).dy;
      await tester.tap(find.byTooltip('Cài đặt'));
      final down = await watch(tester);
      expect(find.byType(PageScaffold), findsOneWidget);
      final below = down.last;
      expect(below, greaterThan(above));
      expect(down, contains(allOf(greaterThan(above), lessThan(below))));
      expect(down, everyElement(inInclusiveRange(above, below)));

      await tester.tap(find.byTooltip('Quay lại'));
      final up = await watch(tester);
      expect(up.last, above);
      expect(up, everyElement(inInclusiveRange(above, below)));
    });

    testWidgets('the cover still goes to the player from either', (
      tester,
    ) async {
      await openTabs(tester);
      Set<double> sizes() => {
        for (final it in find.byType(Artwork).evaluate()) it.size!.width,
      };

      Future<void> openPlayerAndBack() async {
        for (final target in [
          find
              .descendant(
                of: find.byType(PlayerDeck),
                matching: find.byType(ListTile),
              )
              .hitTestable(),
          find.byTooltip('Quay lại').hitTestable(),
        ]) {
          await tester.tap(target);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          final before = sizes();
          await tester.pump(const Duration(milliseconds: 50));
          // The other covers keep their size.
          expect(sizes().difference(before), isNotEmpty);
          await tester.pumpAndSettle();
        }
      }

      await openPlayerAndBack();
      await tester.tap(find.byTooltip('Cài đặt'));
      await tester.pumpAndSettle();
      await openPlayerAndBack();
      expect(find.byType(PageScaffold), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('a card on the home screen', () {
    /// What is between the card and the player.
    Finder flying(WidgetTester tester) => find.byWidgetPredicate(
      (it) =>
          it is Artwork &&
          it.width == null &&
          it.decodeWidth == PlayerCover.largeSize,
    );

    Future<TestApp> openHome(WidgetTester tester) async {
      final app = TestApp(FakeBackend(catalogueHandlers()));
      await app.open(tester, const MainTabs());
      await settleAnswers(tester);
      return app;
    }

    Future<double> widthOnTheWay(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      return tester.getSize(flying(tester)).width;
    }

    final onItsWay = allOf(greaterThan(182), lessThan(330));

    testWidgets('sends its cover to the player and back', (tester) async {
      final app = await openHome(tester);
      // The deck has the same song, and so may other cards.
      final song = tester.widget<SongCard>(find.byType(SongCard).first).song;
      await app.songHandler.playSongs([song]);
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byType(SongCard).first);
        expect(await widthOnTheWay(tester), onItsWay);
        await tester.pumpAndSettle();
        expect(flying(tester), findsNothing);

        await tester.tap(find.byTooltip('Quay lại'));
        expect(await widthOnTheWay(tester), onItsWay);
        await tester.pumpAndSettle();
        expect(find.byType(PlayerView), findsNothing);
      }
      // The deck takes over from the card.
      await tester.tap(find.byType(ListTile));
      expect(
        await widthOnTheWay(tester),
        allOf(greaterThan(56), lessThan(330)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    for (final (name, delay) in [
      ('at once', null),
      ('a little later', const Duration(milliseconds: 80)),
      ('after the player has opened', const Duration(seconds: 2)),
    ]) {
      testWidgets('sends the cover of a song that starts $name', (
        tester,
      ) async {
        final app = await openHome(tester);
        final cards = tester.widgetList<SongCard>(find.byType(SongCard));
        await app.songHandler.playSongs([cards.elementAt(1).song]);
        await tester.pumpAndSettle();
        if (delay != null) {
          final slowness = app.player.slowness = Completer<void>();
          Timer(delay, slowness.complete);
        }
        await tester.tap(find.byType(SongCard).first);
        final widths = <double>{};
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          if (flying(tester).evaluate().isNotEmpty) {
            widths.add(tester.getSize(flying(tester)).width);
          }
        }
        expect(
          widths.where((it) => it > 182 && it < 330).length,
          greaterThan(8),
        );
        expect(find.byType(PlayerView), findsOneWidget);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
      'sends its cover although the player names the old song again',
      (tester) async {
        final app = await openHome(tester);
        final cards = tester.widgetList<SongCard>(find.byType(SongCard));
        await app.songHandler.playSongs([cards.elementAt(1).song]);
        await tester.pumpAndSettle();
        final old = app.songHandler.mediaItem.value;
        await tester.tap(find.byType(SongCard).first);
        final current = app.songHandler.mediaItem.value;
        expect(current?.id, isNot(old?.id));
        await tester.idle();
        app.songHandler.mediaItem.add(old);
        expect(await widthOnTheWay(tester), onItsWay);
        app.songHandler.mediaItem.add(current);
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Quay lại'));
        expect(await widthOnTheWay(tester), onItsWay);
        await tester.pumpAndSettle();
      },
    );

    testWidgets('opens one player when it is tapped twice', (tester) async {
      final app = await openHome(tester);
      final slowness = app.player.slowness = Completer<void>();
      await tester.tap(find.byType(SongCard).first);
      await tester.tap(find.byType(SongCard).first);
      slowness.complete();
      await tester.pump(AppMotion.patience);
      await tester.pumpAndSettle();
      expect(find.byType(PlayerView, skipOffstage: false), findsOneWidget);
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pumpAndSettle();
      expect(find.byType(PlayerView, skipOffstage: false), findsNothing);
    });

    testWidgets('does not take back the cover of another song', (tester) async {
      final app = await openHome(tester);
      await tester.tap(find.byType(SongCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(PlayerView), findsOneWidget);
      final first = app.songHandler.mediaItem.value?.id;
      await app.songHandler.skipToNext();
      await tester.pumpAndSettle();
      expect(app.songHandler.mediaItem.value?.id, isNot(first));
      await tester.tap(find.byTooltip('Quay lại'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(flying(tester), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(MainTabs), findsOneWidget);
    });

    testWidgets('stays when animations are off', (tester) async {
      turnAnimationsOff(tester);
      await openHome(tester);
      await tester.tap(find.byType(SongCard).first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(flying(tester), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(PlayerView), findsOneWidget);
    });
  });

  testWidgets('the large cover is never blank while it loads', (tester) async {
    final before = CachedNetworkImageProvider.defaultCacheManager;
    CachedNetworkImageProvider.defaultCacheManager = SlowPictures();
    addTearDown(() => CachedNetworkImageProvider.defaultCacheManager = before);
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: PlayerCover(
            id: 's',
            image: 'images/slow.png',
            size: 300,
            radius: 12,
            canFly: true,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(
      tester
          .widgetList<Artwork>(find.byType(Artwork))
          .map((it) => it.decodeWidth),
      [PlayerCover.largeSize, PlayerCover.cardSize, PlayerCover.smallSize],
    );
    final plain = find.byWidgetPredicate(
      (it) => it is ColoredBox && it.color == AppColors.skeleton,
    );
    expect(tester.getSize(plain), const Size.square(300));
  });

  group('the cover', () {
    // One deck on the screen and one on a tab behind it.
    const view = Scaffold(
      body: Column(children: [PlayerDeck(), Spacer(), PlayerDeck()]),
    );

    final onItsWay = allOf(greaterThan(56), lessThan(330));
    final flying = find.byWidgetPredicate(
      (it) => it is Hero && it.tag == PlayerCover.tag,
      skipOffstage: false,
    );
    List<double> coverSizes(WidgetTester tester) => [
      for (final cover in find.byType(Artwork).evaluate()) cover.size!.width,
    ];

    testWidgets('goes to the player and back, twice', (tester) async {
      final app = TestApp(FakeBackend({}));
      await app.songHandler.playSongs(songs);
      await app.open(tester, view);
      final decks = find.byType(ListTile);
      final start = tester.getRect(
        find.descendant(of: decks.last, matching: find.byType(Artwork)),
      );
      for (var i = 0; i < 2; i++) {
        await tester.tap(decks.last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(coverSizes(tester), contains(onItsWay));
        await tester.pumpAndSettle();
        expect(find.byType(PlayerView), findsOneWidget);

        await tester.tap(find.byTooltip('Quay lại'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(coverSizes(tester), contains(onItsWay));
        await tester.pumpAndSettle();
        expect(find.byType(PlayerView), findsNothing);
        expect(
          tester.getRect(
            find.descendant(of: decks.last, matching: find.byType(Artwork)),
          ),
          start,
        );
        expect(flying, findsNothing);
      }
    });

    testWidgets('stays when animations are off', (tester) async {
      turnAnimationsOff(tester);
      final app = TestApp(FakeBackend({}));
      await app.songHandler.playSongs(songs);
      await app.open(tester, view);
      await tester.tap(find.byType(ListTile).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(flying, findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(PlayerView), findsOneWidget);
    });
  });

  group('a removed row', () {
    Widget list(List<String> items) => MaterialApp(
      home: Scaffold(
        body: RemovableList(
          items: items,
          empty: const Text('trống'),
          keyOf: ValueKey.new,
          onReorder: (_, _) {},
          itemBuilder: (_, index) =>
              SizedBox(height: 60, child: Text(items[index])),
        ),
      ),
    );

    for (final removed in ['a', 'b', 'c']) {
      testWidgets('$removed closes its gap', (tester) async {
        await tester.pumpWidget(list(['a', 'b', 'c']));
        final left = ['a', 'b', 'c']..remove(removed);
        await tester.pumpWidget(list(left));
        await tester.pump(halfway);
        expect(find.text(removed), findsOneWidget);
        expect(find.bySemanticsLabel(removed), findsNothing);
        await tester.pumpAndSettle();
        expect(find.text(removed), findsNothing);
        expect(left.map((it) => tester.getTopLeft(find.text(it)).dy), [0, 60]);
      });
    }

    testWidgets('closes its gap before the list says it is empty', (
      tester,
    ) async {
      await tester.pumpWidget(list(['a']));
      await tester.pumpWidget(list([]));
      await tester.pump(AppMotion.collapse ~/ 2);
      expect(find.text('a'), findsOneWidget);
      expect(find.text('trống'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('a'), findsNothing);
      expect(find.text('trống'), findsOneWidget);
    });

    testWidgets('is gone at once when animations are off', (tester) async {
      turnAnimationsOff(tester);
      await tester.pumpWidget(list(['a']));
      await tester.pumpWidget(list([]));
      expect(find.text('trống'), findsOneWidget);
      await tester.pumpWidget(list(['a', 'b', 'c']));
      await tester.pumpWidget(list(['b', 'c']));
      expect(find.text('a'), findsNothing);
      expect(tester.getTopLeft(find.text('b')).dy, 0);
    });
  });

  group('loading', () {
    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(FadeIn),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;

    Future<TestApp> open(WidgetTester tester, AsyncValue<String> value) async {
      final app = TestApp(FakeBackend({}));
      await app.open(
        tester,
        LoaderView(
          value: value,
          onRetry: () {},
          builder: (_, data) => Text(data),
        ),
      );
      return app;
    }

    testWidgets('shows a skeleton after a moment, then fades to the data', (
      tester,
    ) async {
      final value = ValueNotifier<AsyncValue<String>>(const AsyncLoading());
      addTearDown(value.dispose);
      await TestApp(FakeBackend({})).open(
        tester,
        ValueListenableBuilder(
          valueListenable: value,
          builder: (_, value, _) => LoaderView(
            value: value,
            onRetry: () {},
            builder: (_, data) => Text(data),
          ),
        ),
      );
      expect(opacity(tester), 0);
      await tester.pump(const Duration(milliseconds: 150));
      expect(opacity(tester), 0);
      await tester.pumpAndSettle();
      expect(opacity(tester), 1);

      value.value = const AsyncData('songs');
      await tester.pump();
      expect(opacity(tester), 0);
      await tester.pumpAndSettle();
      expect(opacity(tester), 1);

      value.value = const AsyncData('newer songs');
      await tester.pump();
      expect(opacity(tester), 1);
    });

    testWidgets('data that is there already does not fade', (tester) async {
      await open(tester, const AsyncData('songs'));
      expect(opacity(tester), 1);
    });

    testWidgets('nothing fades when animations are off', (tester) async {
      turnAnimationsOff(tester);
      await open(tester, const AsyncLoading());
      expect(opacity(tester), 1);
    });
  });

  group('the heart', () {
    double scale(WidgetTester tester) => tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byType(FavouriteButton),
            matching: find.byType(ScaleTransition),
          ),
        )
        .scale
        .value;

    Future<void> openHeart(WidgetTester tester, Handler add) async {
      final app = TestApp(
        FakeBackend({
          'getDataUser': (_) => json({
            'status': true,
            'data': {'email': 'an@example.com', 'name': 'An', 'image': ''},
          }),
          'getAllFavourite': (_) =>
              json({'status': true, 'success': <String>[]}),
          'addFavourite': add,
        }),
        token: fakeToken('an@example.com'),
      );
      await tester.runAsync(app.auth.restore);
      await app.open(
        tester,
        const Scaffold(body: FavouriteButton(songId: 's')),
      );
      await settleAnswers(tester);
    }

    testWidgets('moves only once the song is saved', (tester) async {
      await openHeart(tester, (_) => json({'status': true}));
      await tester.tap(find.byType(FavouriteButton));
      expect(scale(tester), 1);
      var smallest = 1.0;
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 5));
        if (scale(tester) < smallest) smallest = scale(tester);
      }
      expect(smallest, lessThan(1));
      await tester.pumpAndSettle();
      expect(scale(tester), 1);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });

    testWidgets('does not move when saving fails', (tester) async {
      await openHeart(tester, (_) => json({}, status: 500));
      await tester.tap(find.byType(FavouriteButton));
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump(const Duration(milliseconds: 5));
        expect(scale(tester), 1);
      }
    });
  });
}
