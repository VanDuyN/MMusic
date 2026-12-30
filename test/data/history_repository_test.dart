import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/data/services/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_backend.dart';
import '../support/history_server.dart';
import '../support/memory_session_store.dart';
import '../support/test_container.dart';

void main() {
  late SharedPreferences preferences;
  late ProviderContainer container;
  late HistoryRepository history;

  ProviderContainer start() => testContainer(
    backend: FakeBackend(),
    overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    container = start();
    history = container.read(historyRepositoryProvider.notifier);
  });

  List<String> ids() => container.read(historyRepositoryProvider);

  test('keeps the newest first and each song once', () {
    for (final id in ['1', '2', '1', '3']) {
      history.add(id);
    }
    expect(ids(), ['3', '1', '2']);
  });

  test('adding the newest again changes nothing', () {
    history.add('1');
    var changes = 0;
    container.listen(historyRepositoryProvider, (_, _) => changes++);
    history.add('1');
    expect(changes, 0);
  });

  test('forgets the oldest beyond the limit', () {
    for (var i = 0; i <= HistoryRepository.maxLength; i++) {
      history.add('$i');
    }
    expect(ids(), hasLength(HistoryRepository.maxLength));
    expect(ids(), isNot(contains('0')));
  });

  test('survives a restart, and clear does too', () async {
    history.add('1');
    expect(start().read(historyRepositoryProvider), ['1']);

    history.clear();
    expect(start().read(historyRepositoryProvider), isEmpty);
  });

  test('takes over the list of earlier versions, once', () async {
    SharedPreferences.setMockInitialValues({
      'recent_song_ids': ['2', '1'],
    });
    preferences = await SharedPreferences.getInstance();
    final app = start();
    expect(app.read(historyRepositoryProvider), ['2', '1']);
    app.read(historyRepositoryProvider.notifier).clear();
    expect(start().read(historyRepositoryProvider), isEmpty);
  });

  test('starts empty when the saved list is damaged', () async {
    SharedPreferences.setMockInitialValues({'history': '{"entries": 7'});
    preferences = await SharedPreferences.getInstance();
    expect(start().read(historyRepositoryProvider), isEmpty);
  });

  group('with an account', () {
    late HistoryServer server;

    setUp(() => server = HistoryServer());

    Future<_Device> device({String? email = 'a@b.c'}) async {
      SharedPreferences.setMockInitialValues({});
      final device = _Device(
        server,
        // Each with a store of its own: the mock is shared.
        await SharedPreferences.getInstance(),
        email,
      );
      return device;
    }

    test('a new device gets what others played', () async {
      final phone = await device();
      await phone.logIn();
      phone.history
        ..add('1')
        ..add('2');
      await pumpEventQueue();

      final tablet = await device();
      await tablet.logIn();
      expect(tablet.ids, ['2', '1']);
    });

    test('asks nothing while nobody is logged in', () async {
      final phone = await device(email: null);
      phone.history.add('1');
      await phone.history.sync();
      expect(phone.ids, ['1']);
      expect(phone.backend.requests, isEmpty);
    });

    test('what was played before logging in goes to the account', () async {
      final phone = await device();
      phone.history.add('1');
      await phone.logIn();
      expect(phone.ids, ['1']);
      expect(server.kept['a@b.c']!.songIds, ['1']);

      // And stays there.
      await phone.auth.logout();
      expect(phone.ids, isEmpty);
    });

    test('is kept without a connection and sent later', () async {
      final phone = await device();
      phone.backend.handlers['syncHistory'] = offline;
      await phone.logIn();
      phone.history.add('1');
      await pumpEventQueue();
      expect(phone.ids, ['1']);

      // Not even logging out loses it.
      await phone.auth.logout();
      expect(phone.ids, isEmpty);
      phone.backend.handlers['syncHistory'] = server.call;
      await phone.logIn();
      expect(phone.ids, ['1']);
      expect(server.kept['a@b.c']!.songIds, ['1']);
    });

    test('keeps what is played while the server answers', () async {
      final phone = await device();
      await phone.logIn();
      final answer = Completer<ResponseBody>();
      phone.backend.handlers['syncHistory'] = (_) => answer.future;
      phone.history.add('1');
      await pumpEventQueue();
      phone.history.add('2');
      final before = phone.backend.calls('syncHistory');
      phone.backend.handlers['syncHistory'] = server.call;
      answer.complete(
        json({
          'status': true,
          'success': {'entries': <Object>[], 'clearedAt': 0},
        }),
      );
      await pumpEventQueue();
      expect(phone.ids, ['2']);
      // The second song needed one request more, not one at the same time.
      expect(phone.backend.calls('syncHistory'), before + 1);
      expect(server.kept['a@b.c']!.songIds, ['2']);
    });

    test('clearing reaches the other devices', () async {
      final phone = await device();
      final tablet = await device();
      await phone.logIn();
      phone.history.add('1');
      await pumpEventQueue();
      await tablet.logIn();
      expect(tablet.ids, ['1']);

      phone.history.clear();
      await pumpEventQueue();
      await tablet.history.sync();
      expect(tablet.ids, isEmpty);
    });

    test('an answer for another account is not mixed in', () async {
      final phone = await device();
      final answer = Completer<ResponseBody>();
      phone.backend.handlers['syncHistory'] = (_) => answer.future;
      await phone.logIn();
      await phone.auth.logout();
      expect(phone.ids, isEmpty);
      phone.backend.handlers['syncHistory'] = server.call;
      phone.store.token = fakeToken('d@e.f');
      await phone.auth.restore();
      expect(phone.ids, isEmpty);
      answer.complete(
        json({
          'status': true,
          'success': {
            'entries': [
              {'id': '1', 'playedAt': 5},
            ],
            'clearedAt': 0,
          },
        }),
      );
      await pumpEventQueue();
      expect(phone.ids, isEmpty);
      // The other account had its turn afterwards.
      expect(server.kept, contains('d@e.f'));
    });

    test('forgets a deleted account', () async {
      final phone = await device();
      await phone.logIn();
      phone.history.add('1');
      await pumpEventQueue();
      expect(phone.preferences.getKeys(), contains('history:a@b.c'));
      await phone.auth.logout();
      phone.history.forget('a@b.c');
      expect(phone.preferences.getKeys(), isNot(contains('history:a@b.c')));
    });
  });
}

class _Device {
  _Device(HistoryServer server, this.preferences, this.email)
    : backend = FakeBackend({'syncHistory': server.call}) {
    container.listen(historyRepositoryProvider, (_, _) {});
  }

  final SharedPreferences preferences;
  final String? email;
  final FakeBackend backend;
  final store = MemorySessionStore();

  late final container = testContainer(
    backend: backend,
    store: store,
    overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
  );

  AuthRepository get auth => container.read(authRepositoryProvider.notifier);
  HistoryRepository get history =>
      container.read(historyRepositoryProvider.notifier);
  List<String> get ids => container.read(historyRepositoryProvider);

  Future<void> logIn() async {
    store.token = fakeToken(email!);
    await auth.restore();
    await pumpEventQueue();
  }
}
