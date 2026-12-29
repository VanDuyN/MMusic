import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/audio/playback_memory.dart';
import 'package:mmusic/audio/song_handler.dart';
import 'package:mmusic/data/models/song.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/data/repositories/last_queue_repository.dart';
import 'package:mmusic/data/services/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_audio_player.dart';
import '../support/fake_backend.dart';
import '../support/memory_response_cache.dart';
import '../support/test_container.dart';

Song song(String id) => Song(id: id, name: 'Bài $id', audio: 'audio/$id.mp3');
final songs = [song('1'), song('2'), song('3')];

/// One run of the app; the preferences are what survives between two.
class Run {
  Run(
    this.preferences, {
    Handler? songsByIds,
    FakeAudioPlayer? player,
    MemoryResponseCache? cache,
  }) : player = player ?? FakeAudioPlayer() {
    handler = SongHandler(player: this.player);
    handler.errors.listen((_) => errors++);
    container = testContainer(
      backend: FakeBackend({
        'getAllArist': (_) => json({'status': true, 'success': <Object>[]}),
        'getAllSong': offline,
        'getSongByIds': songsByIds ?? answer(songs),
      }),
      cache: cache,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        songHandlerProvider.overrideWithValue(handler),
      ],
    );
  }

  static Handler answer(List<Song> songs) =>
      (_) => json({
        'status': true,
        'success': [
          for (final song in songs)
            {'_id': song.id, 'name': song.name, 'song': song.audio},
        ],
      });

  final SharedPreferences preferences;
  final FakeAudioPlayer player;
  late final SongHandler handler;
  late final ProviderContainer container;
  int errors = 0;

  Future<void> start() => container.read(playbackMemoryProvider).start();

  List<String> get history => container.read(historyRepositoryProvider);
  LastQueue? get saved => LastQueueRepository(preferences).read();
}

void main() {
  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  void save({
    List<String> ids = const ['1', '2', '3'],
    int index = 1,
    Duration position = const Duration(seconds: 42),
  }) =>
      LastQueueRepository(preferences)
          .save((songIds: ids, index: index, position: position));

  test('continues with the queue of the previous run', () async {
    final first = Run(preferences);
    await first.start();
    await first.handler.playSongs(songs, index: 1);
    await first.handler.seek(const Duration(seconds: 42));
    await first.handler.pause();
    await pumpEventQueue();

    final second = Run(preferences);
    await second.start();

    expect(second.player.ids, ['1', '2', '3']);
    expect(second.handler.mediaItem.value?.id, '2');
    expect(second.player.position, const Duration(seconds: 42));
    expect(second.player.playing, isFalse);
  });

  test('swiping the paused app away keeps the queue', () async {
    final run = Run(preferences);
    await run.start();
    await run.handler.playSongs(songs);
    await run.handler.pause();
    await run.handler.onTaskRemoved();
    await pumpEventQueue();

    expect(run.player.ids, isEmpty);
    expect(run.saved?.songIds, ['1', '2', '3']);
  });

  test('saves the position now and then while playing', () async {
    final run = Run(preferences);
    await run.start();
    await run.handler.playSongs(songs);
    await pumpEventQueue();

    await run.player.seek(const Duration(seconds: 9));
    await pumpEventQueue();
    // The fake announces a seek like a change of the playlist, which saves.
    await run.player.seek(const Duration(seconds: 25));
    await pumpEventQueue();
    expect(run.saved?.position, const Duration(seconds: 25));
  });

  test('songs that are gone do not shift the current one', () async {
    save(ids: ['1', '2', '3'], index: 2);
    final run = Run(
      preferences,
      songsByIds: Run.answer([song('2'), song('3')]),
    );
    await run.start();

    expect(run.handler.mediaItem.value?.id, '3');
    expect(run.player.position, const Duration(seconds: 42));
  });

  test('starts the next song when the current one is gone', () async {
    save();
    final run = Run(
      preferences,
      songsByIds: Run.answer([song('1'), song('3')]),
    );
    await run.start();

    expect(run.handler.mediaItem.value?.id, '3');
    expect(run.player.position, Duration.zero);
  });

  test('leaves alone what the user started in the meantime', () async {
    save();
    final answer = Completer<ResponseBody>();
    final run = Run(preferences, songsByIds: (_) => answer.future);
    final started = run.start();
    await run.handler.playSongs([song('9')]);
    answer.complete(await Run.answer(songs)(RequestOptions()));
    await started;
    await pumpEventQueue();

    expect(run.player.ids, ['9']);
    expect(run.player.playing, isTrue);
    expect(run.saved?.songIds, ['9']);
  });

  test('without a server it stays silent and tries again next time', () async {
    save();
    final run = Run(
      preferences,
      songsByIds: (_) => json({'status': false}, status: 500),
    );
    await run.start();
    await pumpEventQueue();

    expect(run.player.ids, isEmpty);
    expect(run.errors, 0);
    expect(run.saved?.songIds, ['1', '2', '3']);
  });

  test('only what was played enters the history', () async {
    save();
    final run = Run(preferences);
    await run.start();
    await pumpEventQueue();
    expect(run.history, isEmpty);

    await run.handler.play();
    await run.handler.skipToNext();
    await pumpEventQueue();
    expect(run.history, ['3', '2']);
  });

  group('the saved queue', () {
    test('is null when nothing or nonsense was saved', () async {
      final repository = LastQueueRepository(preferences);
      expect(repository.read(), isNull);
      for (final text in [
        'x',
        '[]',
        '{"ids":[],"index":0,"position":0}',
        '{"ids":["1"],"index":1,"position":0}',
        '{"ids":[1],"index":0,"position":0}',
      ]) {
        await preferences.setString('last_queue', text);
        expect(repository.read(), isNull, reason: text);
      }
    });

    test('is cut to what the server accepts, around the current song', () {
      const max = LastQueueRepository.maxLength;
      final ids = [for (var i = 0; i < max + 100; i++) '$i'];
      for (final index in [0, 50, 100, max + 99]) {
        save(ids: ids, index: index);
        final saved = LastQueueRepository(preferences).read()!;
        expect(saved.songIds, hasLength(max));
        expect(saved.songIds[saved.index], '$index');
      }
    });
  });

  test('without the server, the saved songs are not loaded', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    LastQueueRepository(preferences)
        .save((songIds: ['1', '2'], index: 1, position: Duration.zero));
    final cache = MemoryResponseCache()
      ..bodies['getAllSong'] = {
        'success': [
          {'_id': '1', 'song': 'audio/1.mp3'},
          {'_id': '2', 'song': 'audio/2.mp3'},
        ],
      };
    final run = Run(preferences, songsByIds: offline, cache: cache);
    await run.start();
    expect(run.handler.queue.value, isEmpty);
    expect(run.errors, 0);
    expect(run.saved?.songIds, ['1', '2']);
  });
}
