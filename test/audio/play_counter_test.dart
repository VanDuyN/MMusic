import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/audio/play_counter.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/models/song.dart';

import '../support/fake_audio_player.dart';
import '../support/fake_backend.dart';
import '../support/test_container.dart';

const songs = [
  Song(id: '1', name: 'Một', audio: 'audio/1.mp3'),
  Song(id: '2', name: 'Hai', audio: 'audio/2.mp3'),
];

void main() {
  late FakeAudioPlayer player;
  late SongHandler handler;
  late List<Object?> counted;

  Future<void> start({Handler? answer}) async {
    counted = [];
    player = FakeAudioPlayer();
    handler = SongHandler(player: player);
    final container = testContainer(
      backend: FakeBackend({
        'countPlay': (request) {
          counted.add((request.data as Map<String, dynamic>)['id']);
          return (answer ?? (_) => json({'status': true}))(request);
        },
      }),
      overrides: [songHandlerProvider.overrideWithValue(handler)],
    );
    container.read(playCounterProvider).start();
    await handler.playSongs(songs);
    await player.seek(Duration.zero);
    await pumpEventQueue();
  }

  /// Plays from where the song is, a second at a time.
  Future<void> listen(int seconds) async {
    for (var i = 0; i < seconds; i++) {
      player.tick(player.position + const Duration(seconds: 1));
    }
    await pumpEventQueue();
  }

  test('counts a song once after 30 seconds', () async {
    await start();
    await listen(29);
    expect(counted, isEmpty);
    await listen(1);
    expect(counted, ['1']);
    await listen(60);
    expect(counted, ['1']);
  });

  test('half of a short song is enough', () async {
    await start();
    handler.mediaItem.add(
      const MediaItem(id: '1', title: 'Một', duration: Duration(seconds: 20)),
    );
    await listen(9);
    expect(counted, isEmpty);
    await listen(1);
    expect(counted, ['1']);
  });

  test('moving the slider is not listening', () async {
    await start();
    await listen(5);
    await player.seek(const Duration(seconds: 90));
    await listen(24);
    expect(counted, isEmpty);
    await player.seek(const Duration(seconds: 40));
    await listen(1);
    expect(counted, ['1']);
  });

  test('starts anew for the next song and for a repeat', () async {
    await start();
    await listen(20);
    await handler.skipToNext();
    await listen(20);
    expect(counted, isEmpty);
    await listen(11);
    expect(counted, ['2']);
    await player.seek(Duration.zero);
    await listen(31);
    expect(counted, ['2', '2']);
  });

  test('a server that cannot be reached disturbs nothing', () async {
    await start(answer: offline);
    await listen(31);
    expect(counted, ['1'], reason: 'not sent again either');
    expect(player.playing, isTrue);
  });
}
