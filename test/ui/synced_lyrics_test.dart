import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/features/player/view/player_view.dart';
import 'package:mmusic/ui/features/player/widgets/synced_lyrics.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';
import '../support/sample_catalogue.dart';

void main() {
  /// Forty lines, one a second from the first second on.
  final lyrics = [
    for (var i = 1; i <= 40; i++)
      '[00:${'$i'.padLeft(2, '0')}.00]${i == 3 ? '' : 'Câu $i'}',
  ].join('\n');

  Future<TestApp> play(WidgetTester tester) async {
    final app = TestApp(FakeBackend(catalogueHandlers()));
    await app.open(tester, const PlayerView());
    final songs = await tester.runAsync(app.catalog.songs);
    await app.songHandler.playSongs([
      songs![0].copyWith(syncedLyrics: lyrics),
      songs[0],
    ]);
    app.player.setDuration(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    return app;
  }

  Color? colorOf(WidgetTester tester, String words) =>
      tester.widget<Text>(find.text(words)).style?.color;

  double middleOf(WidgetTester tester, Finder finder) =>
      tester.getCenter(finder).dy;

  testWidgets('the line being sung stands out and stays in view', (
    tester,
  ) async {
    final app = await play(tester);
    expect(colorOf(tester, 'Câu 1'), AppColors.text50);

    app.player.tick(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(colorOf(tester, 'Câu 1'), AppColors.accentLight);
    expect(colorOf(tester, 'Câu 2'), AppColors.text50);

    final title = middleOf(tester, find.text('Lời'));
    app.player.tick(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(colorOf(tester, 'Câu 1'), AppColors.text50);
    expect(colorOf(tester, 'Câu 20'), AppColors.accentLight);
    expect(
      middleOf(tester, find.text('Câu 20')),
      closeTo(middleOf(tester, find.byType(SyncedLyrics)), 30),
    );
    // The page itself stays where it was.
    expect(middleOf(tester, find.text('Lời')), title);
  });

  testWidgets('the last line can be read above the buttons of the phone', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.resetPadding);
    await play(tester);
    tester.view.physicalSize = const Size(480, 700);
    await tester.pumpAndSettle();
    await tester.drag(find.text('Lời'), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(SyncedLyrics)).dy,
      lessThan(700 - 48),
    );
  });

  testWidgets('tapping a line plays from there', (tester) async {
    final app = await play(tester);
    await tester.ensureVisible(find.text('Câu 4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Câu 4'));
    await tester.pumpAndSettle();
    expect(app.player.position, const Duration(seconds: 4));
    expect(colorOf(tester, 'Câu 4'), AppColors.accentLight);
  });

  testWidgets('stays where the user scrolls it for a moment', (tester) async {
    final app = await play(tester);
    await tester.ensureVisible(find.byType(SyncedLyrics));
    await tester.pumpAndSettle();
    app.player.tick(const Duration(seconds: 20));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(SyncedLyrics), const Offset(0, 200));
    await tester.pump();
    final place = middleOf(tester, find.text('Câu 20'));
    app.player.tick(const Duration(seconds: 21));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(middleOf(tester, find.text('Câu 20')), place);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(
      middleOf(tester, find.text('Câu 21')),
      closeTo(middleOf(tester, find.byType(SyncedLyrics)), 30),
    );
  });

  testWidgets('tells a screen reader the line and the pauses', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await play(tester);
    app.player.tick(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.text('Câu 2')),
      isSemantics(label: 'Câu 2', isButton: true, isSelected: true),
    );
    expect(find.bySemanticsLabel('Đoạn không lời'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a song without times shows its words as before', (tester) async {
    final app = await play(tester);
    expect(find.byType(SyncedLyrics), findsOneWidget);
    await app.songHandler.skipToNext();
    await tester.pumpAndSettle();
    expect(find.byType(SyncedLyrics), findsNothing);
    expect(find.text('Lời của bài một'), findsOneWidget);
  });
}
