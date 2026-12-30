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

    app.player.tick(const Duration(seconds: 20));
    await tester.pumpAndSettle();
    expect(colorOf(tester, 'Câu 1'), AppColors.text50);
    expect(colorOf(tester, 'Câu 20'), AppColors.accentLight);
    expect(
      middleOf(tester, find.text('Câu 20')),
      closeTo(middleOf(tester, find.byType(SyncedLyrics)), 30),
    );
  });

  group('on a phone of 1080 x 2400', () {
    const height = 2400 / 2.625;
    const buttons = 48.0;

    /// Four lines, as in the songs of the sample server.
    const four =
        '[00:02.22]Câu 1\n[00:06.67]Câu 2\n[00:11.11]Câu 3\n[00:15.56]Câu 4';

    Future<TestApp> playOnPhone(WidgetTester tester, String words) async {
      final app = TestApp(FakeBackend(catalogueHandlers()));
      await app.open(tester, const PlayerView());
      tester.view
        ..devicePixelRatio = 2.625
        ..physicalSize = const Size(1080, 2400)
        ..padding = const FakeViewPadding(top: 136, bottom: buttons * 2.625)
        ..viewPadding = const FakeViewPadding(
          top: 136,
          bottom: buttons * 2.625,
        );
      addTearDown(tester.view.reset);
      final songs = await tester.runAsync(app.catalog.songs);
      await app.songHandler.playSongs([
        songs![0].copyWith(syncedLyrics: words),
      ]);
      app.player.setDuration(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      return app;
    }

    void expectReadable(WidgetTester tester, String words) {
      final line = tester.getRect(
        find.ancestor(of: find.text(words), matching: find.byType(InkWell)),
      );
      expect(line.bottom, lessThanOrEqualTo(height - buttons), reason: words);
      expect(line.top, greaterThan(0), reason: words);
    }

    testWidgets('every line can be read while it is sung', (tester) async {
      final app = await playOnPhone(tester, four);
      final before = middleOf(tester, find.text('Lời'));
      for (final (index, seconds) in [3, 7, 12, 16, 30].indexed) {
        app.player.tick(Duration(seconds: seconds));
        await tester.pumpAndSettle();
        expectReadable(tester, 'Câu ${index < 4 ? index + 1 : 4}');
      }
      // The page moved, and no further than it had to.
      expect(middleOf(tester, find.text('Lời')), lessThan(before));
      expect(find.byTooltip('Tạm dừng').hitTestable(), findsOneWidget);
    });

    testWidgets('so can the lines of a long song', (tester) async {
      final app = await playOnPhone(tester, lyrics);
      for (final second in [1, 6, 7, 20, 40]) {
        app.player.tick(Duration(seconds: second, milliseconds: 200));
        await tester.pumpAndSettle();
        expectReadable(tester, 'Câu $second');
      }
    });

    testWidgets('the page stays where the user moves it for a moment', (
      tester,
    ) async {
      final app = await playOnPhone(tester, four);
      app.player.tick(const Duration(seconds: 12));
      await tester.pumpAndSettle();
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Lời')),
      );
      await finger.moveBy(const Offset(0, -40));
      await finger.moveBy(const Offset(0, 300));
      await tester.pump();
      final place = middleOf(tester, find.text('Lời'));
      app.player.tick(const Duration(seconds: 16));
      await tester.pump();
      // Not even after the moment, as long as the finger is there.
      await tester.pump(const Duration(seconds: 6));
      await tester.pump(const Duration(seconds: 1));
      expect(middleOf(tester, find.text('Lời')), place);

      await finger.up();
      await tester.pump(const Duration(seconds: 1));
      expect(middleOf(tester, find.text('Lời')), place);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expectReadable(tester, 'Câu 4');
    });

    testWidgets('jumps when animations are off', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final app = await playOnPhone(tester, four);
      app.player.tick(const Duration(seconds: 16));
      await tester.pump();
      await tester.pump();
      expectReadable(tester, 'Câu 4');
      expect(tester.binding.transientCallbackCount, 0);
    });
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
