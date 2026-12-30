import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/models/song.dart';

import '../support/fake_audio_player.dart';

Song song(String id, {String audio = 'audio/x.mp3'}) => Song.fromJson({
  '_id': id,
  'name': 'Bài $id',
  'song': audio,
  'image': 'images/$id.png',
  'lirics': 'lời $id',
  'syncedLyrics': '[00:01.00]lời $id',
});

void main() {
  late FakeAudioPlayer player;
  late SongHandler handler;
  late int errors;

  final songs = [song('1'), song('2'), song('3')];

  setUp(() {
    player = FakeAudioPlayer();
    handler = SongHandler(player: player);
    errors = 0;
    handler.errors.listen((_) => errors++);
  });

  test('plays a list from the chosen song', () async {
    await handler.playSongs(songs, index: 1);

    expect(player.ids, ['1', '2', '3']);
    expect(player.playing, isTrue);
    expect(handler.mediaItem.value?.title, 'Bài 2');
    expect(handler.mediaItem.value?.lyrics, 'lời 2');
    expect(handler.playbackState.value.playing, isTrue);
  });

  test('announces only the chosen song while a list is loading', () async {
    await handler.playSongs(songs, index: 1);
    final announced = <String?>[];
    handler.mediaItem.listen((item) => announced.add(item?.id));
    await pumpEventQueue();
    announced.clear();

    await handler.playSongs([song('4'), song('5'), song('6')], index: 2);
    await pumpEventQueue();

    expect(announced.toSet(), {'6'});
    expect(handler.currentIndex, 2);
    expect(handler.playbackState.value.queueIndex, 2);
  });

  test('choosing a song of the same list does not load it again', () async {
    await handler.playSongs(songs);
    await handler.playSongs(songs, index: 2);

    expect(player.loads, 1);
    expect(handler.mediaItem.value?.id, '3');
  });

  test('choosing the current song keeps its position', () async {
    await handler.playSongs(songs);
    await player.seek(const Duration(seconds: 40));
    await handler.playSongs(songs);

    expect(player.position, const Duration(seconds: 40));
  });

  test('another list with the same first song replaces the queue', () async {
    await handler.playSongs(songs);
    await handler.playSongs([songs[0], songs[2]]);

    expect(player.ids, ['1', '3']);
  });

  test('songs without audio are left out of the queue', () async {
    await handler.playSongs([
      songs[0],
      song('x', audio: ''),
      songs[1],
    ], index: 2);

    expect(player.ids, ['1', '2']);
    expect(handler.mediaItem.value?.id, '2');
    expect(errors, 0);
  });

  test('a song without audio reports an error and changes nothing', () async {
    await handler.playSongs(songs);
    await handler.playSongs([song('x', audio: '')]);
    await pumpEventQueue();

    expect(errors, 1);
    expect(player.ids, ['1', '2', '3']);
  });

  test('an empty list does nothing', () async {
    await handler.playSongs([]);
    expect(player.loads, 0);
  });

  test('a load that fails is reported and can be tried again', () async {
    player.failWith = PlayerException(0, 'gone', 0);
    await handler.playSongs([songs[0]]);
    await pumpEventQueue();
    expect(errors, 1);
    expect(player.playing, isFalse);

    await handler.playSongs([songs[0]]);
    expect(player.loads, 2);
    expect(player.playing, isTrue);
  });

  test('goes on after a broken last song when the list repeats', () async {
    player.loopMode = LoopMode.all;
    player.failWith = PlayerException(0, 'gone', 2);
    await handler.playSongs(songs, index: 2);
    expect(player.playing, isTrue);
  });

  test('stops after a broken last song otherwise', () async {
    player.failWith = PlayerException(0, 'gone', 2);
    await handler.playSongs(songs, index: 2);
    expect(player.playing, isFalse);
  });

  test('a load replaced by a newer one is not an error', () async {
    player.failWith = PlayerInterruptedException('newer');
    await handler.playSongs(songs);
    await pumpEventQueue();

    expect(errors, 0);
    expect(player.playing, isFalse);
  });

  group('while a slow song is loading', () {
    late Completer<void> slow;
    setUp(() => slow = player.slowness = Completer());

    test('another song of the list replaces it', () async {
      final first = handler.playSongs(songs, index: 1);
      await pumpEventQueue();
      await handler.playSongs(songs, index: 2);
      expect(handler.mediaItem.value?.id, '3');
      expect(player.playing, isTrue);

      slow.complete();
      await first;
      expect(player.ids, ['1', '2', '3']);
      expect(handler.mediaItem.value?.id, '3');
      expect(errors, 0);
    });

    test('choosing it again does not start over', () async {
      final first = handler.playSongs(songs, index: 1);
      await pumpEventQueue();
      await handler.playSongs(songs, index: 1);
      expect(player.loads, 1);
      slow.complete();
      await first;
      expect(player.playing, isTrue);
    });

    test('next moves on and still plays', () async {
      final first = handler.playSongs(songs);
      await pumpEventQueue();
      await handler.skipToNext();
      expect(handler.mediaItem.value?.id, '2');
      expect(player.playing, isTrue);
      slow.complete();
      await first;
    });

    test('next does not start a queue that was only restored', () async {
      final first = handler.prepareSongs(songs);
      await pumpEventQueue();
      await handler.skipToNext();
      expect(handler.mediaItem.value?.id, '2');
      expect(player.playing, isFalse);
      slow.complete();
      await first;
    });

    test('pausing keeps it from starting', () async {
      final first = handler.playSongs(songs);
      await pumpEventQueue();
      await handler.pause();
      slow.complete();
      await first;
      expect(player.playing, isFalse);
    });
  });

  test('next and previous leave a song that repeats', () async {
    await handler.playSongs(songs, index: 1);
    await handler.setRepeatMode(AudioServiceRepeatMode.one);

    await handler.skipToNext();
    expect(handler.mediaItem.value?.id, '3');
    expect(handler.hasNext, isFalse);
    await handler.skipToPrevious();
    expect(handler.mediaItem.value?.id, '2');
    await handler.playSongs(songs.take(1).toList());
    expect(handler.hasNext || handler.hasPrevious, isFalse);
  });

  test('previous restarts the song after three seconds', () async {
    await handler.playSongs(songs, index: 1);
    await player.seek(const Duration(seconds: 10));

    await handler.skipToPrevious();
    expect(handler.mediaItem.value?.id, '2');
    expect(player.position, Duration.zero);

    await handler.skipToPrevious();
    expect(handler.mediaItem.value?.id, '1');
  });

  test('repeat goes through off, all and one', () async {
    AudioServiceRepeatMode mode() => handler.playbackState.value.repeatMode;

    expect(mode(), AudioServiceRepeatMode.none);
    await handler.cycleRepeatMode();
    expect(mode(), AudioServiceRepeatMode.all);
    await handler.cycleRepeatMode();
    expect(mode(), AudioServiceRepeatMode.one);
    await handler.cycleRepeatMode();
    expect(mode(), AudioServiceRepeatMode.none);
  });

  test('shuffle changes the play order but not the queue', () async {
    await handler.playSongs(songs);
    await handler.toggleShuffle();

    expect(
      handler.playbackState.value.shuffleMode,
      AudioServiceShuffleMode.all,
    );
    expect(handler.playOrder, [2, 1, 0]);
    expect(handler.queue.value.map((item) => item.id), ['1', '2', '3']);
  });

  test('a song can be played next or last', () async {
    await handler.playSongs(songs, index: 1);
    expect(await handler.playNext(song('4')), isTrue);
    expect(await handler.addToQueue(song('5')), isTrue);

    expect(player.ids, ['1', '2', '4', '3', '5']);
    expect(handler.mediaItem.value?.id, '2');
  });

  test('next and last hold while shuffling too', () async {
    await handler.playSongs(songs, index: 1);
    await handler.playNext(song('4'));
    await handler.addToQueue(song('5'));

    // The songs are 1, 2, 4, 3, 5 now, and 2 is playing.
    final order = player.shuffleOrder!.indices;
    expect(order.indexOf(2), order.indexOf(1) + 1);
    expect(order.last, 4);
  });

  test('a song added to an empty queue is played', () async {
    expect(await handler.addToQueue(song('4')), isTrue);
    expect(player.ids, ['4']);
    expect(player.playing, isTrue);
  });

  test('a song without audio cannot be added', () async {
    await handler.playSongs(songs);
    expect(await handler.playNext(song('x', audio: '')), isFalse);
    expect(player.ids, ['1', '2', '3']);
    await pumpEventQueue();
    expect(errors, 1);
  });

  test('a song that was taken out goes back to its place', () async {
    await handler.playSongs(songs);
    for (final index in [0, 1, 2]) {
      final removed = await handler.take(index);
      expect(player.ids, hasLength(songs.length - 1));
      await handler.putBack(removed!);
      expect(player.ids, songs.map((song) => song.id));
    }
  });

  test('a song goes back to its turn while shuffling', () async {
    await handler.playSongs(songs);
    await handler.toggleShuffle();
    // The order the fake player plays in.
    player.shuffleOrder!.indices.setAll(0, [2, 1, 0]);
    for (final index in [0, 1, 2]) {
      await handler.putBack((await handler.take(index))!);
      expect(player.ids, songs.map((song) => song.id));
      expect(player.shuffleOrder!.indices, [2, 1, 0]);
    }
  });

  test('the only song cannot be put back', () async {
    await handler.playSongs([songs.first]);
    expect(await handler.take(0), isNull);
    expect(handler.queue.value, isEmpty);
  });

  test('stops at the first song when the queue has ended', () async {
    await handler.playSongs(songs, index: 2);
    player.setProcessingState(ProcessingState.completed);
    await pumpEventQueue();

    expect(player.playing, isFalse);
    expect(handler.mediaItem.value?.id, '1');
  });

  test('stop empties the queue', () async {
    await handler.playSongs(songs);
    await handler.stop();

    expect(handler.mediaItem.value, isNull);
    expect(handler.queue.value, isEmpty);
  });

  test('the queue is announced when it changes, not for every song', () async {
    var announcements = 0;
    handler.queue.skip(1).listen((_) => announcements++);
    await handler.playSongs(songs);
    await pumpEventQueue();
    announcements = 0;

    await handler.skipToNext();
    await handler.toggleShuffle();
    await pumpEventQueue();
    expect(announcements, 0);

    await handler.moveQueueItem(0, 2);
    await handler.addToQueue(song('4'));
    await handler.removeQueueItemAt(0);
    await pumpEventQueue();
    expect(announcements, 3);
    expect(handler.queue.value.map((item) => item.id), player.ids);
  });

  test('only the current song carries its lyrics', () async {
    await handler.playSongs(songs);
    expect(handler.mediaItem.value?.lyrics, 'lời 1');
    expect(handler.mediaItem.value?.syncedLyrics, '[00:01.00]lời 1');
    expect(handler.queue.value.map((item) => item.extras), everyElement(null));
  });

  group('swiping the app away', () {
    test('ends a paused player', () async {
      await handler.playSongs(songs);
      await handler.pause();
      await handler.onTaskRemoved();
      expect(handler.queue.value, isEmpty);
    });

    test('leaves the music playing', () async {
      await handler.playSongs(songs);
      await handler.onTaskRemoved();
      expect(player.playing, isTrue);
      expect(handler.queue.value, hasLength(3));
    });
  });
}
