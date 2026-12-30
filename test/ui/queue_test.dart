import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/widgets/song_tile.dart';
import 'package:mmusic/ui/features/player/view/player_view.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';

Song song(String id, {String audio = 'audio/x.mp3'}) =>
    Song(id: id, name: 'Bài $id', audio: audio, artistName: 'An');

final songs = [song('1'), song('2'), song('3')];

void main() {
  Future<TestApp> pump(WidgetTester tester, Widget view) async {
    final app = TestApp(FakeBackend({}));
    await app.songHandler.playSongs(songs);
    await app.open(tester, view);
    await tester.pumpAndSettle();
    return app;
  }

  Future<TestApp> openQueue(WidgetTester tester) async {
    final app = await pump(tester, const PlayerView());
    await tester.tap(find.byTooltip('Hàng đợi'));
    await tester.pumpAndSettle();
    return app;
  }

  Finder row(String title) =>
      find.ancestor(of: find.text(title), matching: find.byType(ListTile));

  Finder inRow(String title, String tooltip) =>
      find.descendant(of: row(title), matching: find.byTooltip(tooltip));

  testWidgets('a song is played from the queue', (tester) async {
    final app = await openQueue(tester);
    await tester.tap(find.text('Bài 3'));
    await tester.pumpAndSettle();

    expect(app.songHandler.mediaItem.value?.id, '3');
    expect(tester.widget<ListTile>(row('Bài 3')).selected, isTrue);
  });

  testWidgets('a song is removed from the queue', (tester) async {
    final app = await openQueue(tester);
    await tester.tap(inRow('Bài 2', 'Bỏ khỏi hàng đợi'));
    await tester.pumpAndSettle();

    expect(app.player.ids, ['1', '3']);
    expect(find.text('Bài 2'), findsNothing);
  });

  testWidgets('the place of a removed song closes gradually', (tester) async {
    await openQueue(tester);
    double top(String title) => tester.getTopLeft(row(title)).dy;
    final before = top('Bài 3');
    final after = top('Bài 2');
    await tester.tap(inRow('Bài 2', 'Bỏ khỏi hàng đợi'));
    final places = <double>[];
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      places.add(top('Bài 3'));
    }
    expect(
      places.where((it) => it > after && it < before).length,
      greaterThan(8),
    );
    expect(places.last, after);
    expect(find.text('Hoàn tác'), findsOneWidget);
  });

  testWidgets('a removed song can be put back where it was', (tester) async {
    final app = await openQueue(tester);
    await tester.tap(inRow('Bài 2', 'Bỏ khỏi hàng đợi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();

    expect(app.player.ids, ['1', '2', '3']);
    expect(row('Bài 2'), findsOneWidget);
    expect(app.songHandler.mediaItem.value?.id, '1');
  });

  testWidgets('the offer to undo goes away by itself', (tester) async {
    await openQueue(tester);
    await tester.tap(inRow('Bài 2', 'Bỏ khỏi hàng đợi'));
    await tester.pumpAndSettle();
    expect(find.text('Hoàn tác'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('Hoàn tác'), findsNothing);
  });

  testWidgets('removing the last song says that nothing is playing', (
    tester,
  ) async {
    final app = await openQueue(tester);
    await app.preferences.setString('last_queue', 'saved');
    for (final id in ['3', '2', '1']) {
      await tester.tap(inRow('Bài $id', 'Bỏ khỏi hàng đợi'));
      await tester.pumpAndSettle();
    }
    // Stopping the player waits for a stream outside the fake time.
    await tester.runAsync(pumpEventQueue);
    expect(app.player.ids, isEmpty);
    expect(app.preferences.getString('last_queue'), isNull);
    expect(tester.takeException(), isNull);
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('a song is dragged to another place', (tester) async {
    final app = await openQueue(tester);
    final handle = inRow('Bài 1', 'Kéo để đổi thứ tự');
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await tester.pumpAndSettle();

    expect(app.player.ids, ['2', '3', '1']);
    expect(app.songHandler.mediaItem.value?.id, '1');
  });

  testWidgets('a shuffled queue is in play order and cannot be reordered', (
    tester,
  ) async {
    final app = await openQueue(tester);
    await app.songHandler.toggleShuffle();
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(row('Bài 3')).dy,
      lessThan(tester.getTopLeft(row('Bài 1')).dy),
    );
    expect(find.byTooltip('Kéo để đổi thứ tự'), findsNothing);

    await tester.tap(find.text('Bài 2'));
    await tester.pumpAndSettle();
    expect(app.songHandler.mediaItem.value?.id, '2');
  });

  group('the menu of a song', () {
    Future<TestApp> choose(
      WidgetTester tester,
      Song song,
      String action,
    ) async {
      final app = await pump(
        tester,
        Scaffold(
          body: SongTile(song: song, onTap: () {}),
        ),
      );
      await tester.tap(find.byTooltip('Tùy chọn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      return app;
    }

    testWidgets('plays it next', (tester) async {
      final app = await choose(tester, song('4'), 'Phát tiếp theo');
      expect(app.player.ids, ['1', '4', '2', '3']);
      expect(find.text('Bài hát sẽ được phát tiếp theo'), findsOneWidget);
    });

    testWidgets('adds it to the queue', (tester) async {
      final app = await choose(tester, song('4'), 'Thêm vào hàng đợi');
      expect(app.player.ids, ['1', '2', '3', '4']);
      expect(find.text('Đã thêm vào hàng đợi'), findsOneWidget);
    });

    testWidgets('does not claim to have added a song without audio', (
      tester,
    ) async {
      await choose(tester, song('x', audio: ''), 'Thêm vào hàng đợi');
      expect(find.text('Đã thêm vào hàng đợi'), findsNothing);
    });
  });
}
