import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/theme/cover_color.dart';
import 'package:mmusic/ui/core/widgets/play_pause_button.dart';
import 'package:mmusic/ui/features/player/widgets/player_controls.dart';

import '../support/fake_backend.dart';
import '../support/pump_app.dart';

const songs = [
  Song(id: '1', name: 'Bài 1', audio: 'audio/x.mp3', artistName: 'An'),
  Song(id: '2', name: 'Bài 2', audio: 'audio/x.mp3', artistName: 'An'),
];

void main() {
  Future<TestApp> open(WidgetTester tester) async {
    final app = TestApp(FakeBackend({}));
    await app.songHandler.playSongs(songs);
    await app.open(tester, const Scaffold(body: PlayerControls()));
    await tester.pumpAndSettle();
    return app;
  }

  IconButton button(WidgetTester tester, String tooltip) => tester.widget(
    find.ancestor(
      of: find.byTooltip(tooltip),
      matching: find.byType(IconButton),
    ),
  );

  testWidgets('"next" is off at the end of the queue, "previous" never is', (
    tester,
  ) async {
    final app = await open(tester);
    expect(button(tester, 'Bài tiếp theo').onPressed, isNotNull);
    expect(button(tester, 'Phát lại từ đầu').onPressed, isNotNull);

    await tester.tap(find.byTooltip('Bài tiếp theo'));
    await tester.pumpAndSettle();
    expect(app.songHandler.mediaItem.value?.id, '2');
    expect(button(tester, 'Bài tiếp theo').onPressed, isNull);
    expect(button(tester, 'Bài trước').onPressed, isNotNull);

    // Repeating the queue, there is a next song again.
    await app.songHandler.cycleRepeatMode();
    await tester.pumpAndSettle();
    expect(button(tester, 'Bài tiếp theo').onPressed, isNotNull);
  });

  testWidgets('repeat and shuffle say whether they are on', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester);
    expect(
      tester.getSemantics(find.byTooltip('Phát ngẫu nhiên: tắt')),
      isSemantics(hasToggledState: true, isToggled: false),
    );
    await tester.tap(find.byTooltip('Phát ngẫu nhiên: tắt'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byTooltip('Phát ngẫu nhiên: bật')),
      isSemantics(hasToggledState: true, isToggled: true),
    );
    semantics.dispose();
  });

  for (final width in [280.0, 320.0, 800.0]) {
    testWidgets('every button is large enough at a width of $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(tester);
      for (final element in find.byType(IconButton).evaluate()) {
        expect(element.size!.width, greaterThanOrEqualTo(48));
        expect(element.size!.height, greaterThanOrEqualTo(48));
      }
      final play = tester.getSize(find.byType(PlayPauseButton)).width;
      expect(play, inInclusiveRange(64, 84));
    });
  }

  test('white text can be read on every cover colour', () {
    for (final color in [...coverColors, AppColors.primaryStrong]) {
      expect(1.05 / (color.computeLuminance() + 0.05), greaterThan(4.5));
    }
  });

  testWidgets('a song that is still loading is shown as such', (tester) async {
    final app = TestApp(FakeBackend({}));
    await app.open(
      tester,
      const Scaffold(body: Center(child: PlayPauseButton(size: 32))),
    );
    final slow = app.player.slowness = Completer();
    final playing = app.songHandler.playSongs([
      const Song(id: '1', name: 'Bài 1', audio: '1.mp3'),
    ]);
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    slow.complete();
    await playing;
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
  });
}
