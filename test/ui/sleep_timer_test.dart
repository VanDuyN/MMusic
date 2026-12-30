import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/features/player/view/player_view.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';

void main() {
  Future<TestApp> pump(WidgetTester tester) async {
    final app = TestApp(FakeBackend({}));
    await app.songHandler.playSongs(const [
      Song(id: '1', name: 'Bài 1', audio: 'audio/x.mp3'),
    ]);
    await app.open(tester, const PlayerView());
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> choose(WidgetTester tester, String choice) async {
    await tester.tap(find.byTooltip(RegExp('^Hẹn giờ tắt nhạc')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(choice));
    await tester.pumpAndSettle();
  }

  testWidgets('pauses the music after the chosen time, player closed or not', (
    tester,
  ) async {
    final app = await pump(tester);
    await choose(tester, 'Sau 15 phút');
    expect(find.byIcon(Icons.bedtime), findsOneWidget);

    await tester.pumpWidget(app.wrap(const Text('elsewhere')));
    await tester.pump(const Duration(minutes: 14));
    expect(app.player.playing, isTrue);
    await tester.pump(const Duration(minutes: 1));
    expect(app.player.playing, isFalse);

    // Playing again is not stopped again.
    await app.songHandler.play();
    await tester.pump(const Duration(hours: 2));
    expect(app.player.playing, isTrue);
  });

  testWidgets('a new choice replaces the old one', (tester) async {
    final app = await pump(tester);
    await choose(tester, 'Sau 15 phút');
    await choose(tester, 'Sau 30 phút');
    await tester.pump(const Duration(minutes: 20));
    expect(app.player.playing, isTrue);
    await tester.pump(const Duration(minutes: 10));
    expect(app.player.playing, isFalse);
  });

  testWidgets('says when the music stops, and can be turned off', (
    tester,
  ) async {
    final app = await pump(tester);
    await tester.tap(find.byTooltip(RegExp('^Hẹn giờ tắt nhạc')));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ hẹn giờ'), findsNothing);
    await tester.tap(find.text('Sau 60 phút'));
    await tester.pumpAndSettle();

    // Said without opening the menu, too.
    await tester.tap(find.byTooltip(RegExp('Nhạc dừng lúc')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nhạc dừng lúc'), findsOneWidget);
    await tester.tap(find.text('Bỏ hẹn giờ'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.bedtime), findsNothing);
    await tester.pump(const Duration(hours: 2));
    expect(app.player.playing, isTrue);
  });
}
