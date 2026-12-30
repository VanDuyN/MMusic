import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/data/services/preferences.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/features/home/view_model/for_you_view_model.dart';

import '../../support/fake_backend.dart';
import '../../support/logged_in_backend.dart';
import '../../support/memory_preferences.dart';
import '../../support/memory_session_store.dart';
import '../../support/test_container.dart';

void main() {
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() async {
    backend = FakeBackend(loggedInHandlers());
    final preferences = await memoryPreferences();
    container = testContainer(
      backend: backend,
      store: MemorySessionStore(fakeToken('a@b.c')),
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    )..listen(forYouProvider, (_, _) {});
  });

  Future<List<String>> ids() async => [
    for (final song in await container.read(forYouProvider.future)) song.id,
  ];
  Future<void> login() =>
      container.read(authRepositoryProvider.notifier).restore();
  void answer(Handler handler) =>
      backend.handlers['getSuggestedSongs'] = handler;

  test('is the start of the catalogue for a guest', () async {
    expect(await ids(), ['s1', 's2', 's3']);
    expect(backend.calls('getSuggestedSongs'), 0);
  });

  test('is what the server suggests to an account, in its order', () async {
    await login();
    expect(await ids(), ['s3', 's2']);
    final asked = backend.requests.lastWhere(
      (request) => request.path.endsWith('getSuggestedSongs'),
    );
    expect(bodyOf(asked), {'email': 'a@b.c', 'limit': 20});

    await container.read(authRepositoryProvider.notifier).logout();
    expect(await ids(), ['s1', 's2', 's3']);
  });

  test('sends what was played before it asks', () async {
    await login();
    await ids();
    final paths = [for (final request in backend.requests) request.path];
    expect(
      paths.indexWhere((path) => path.endsWith('syncHistory')),
      lessThan(paths.indexWhere((path) => path.endsWith('getSuggestedSongs'))),
    );
  });

  test('leaves out songs the catalogue does not have', () async {
    answer(
      (_) => json({
        'status': true,
        'success': ['gone', 's2'],
      }),
    );
    await login();
    expect(await ids(), ['s2']);
  });

  final useless = <String, Handler>{
    'no connection': offline,
    'an older server': (_) => json({'status': false}, status: 404),
    'an odd answer': (_) => json({'status': true, 'success': 'x'}),
    'nothing': (_) => json({'status': true, 'success': <Object>[]}),
  };
  for (final MapEntry(key: name, value: handler) in useless.entries) {
    test('falls back to the start of the catalogue on $name', () async {
      answer(handler);
      await login();
      expect(await ids(), ['s1', 's2', 's3']);
    });
  }

  test('stays while songs play, and asks again with the catalogue', () async {
    await login();
    await ids();
    final before = backend.calls('getSuggestedSongs');
    container.read(historyRepositoryProvider.notifier).add('s1');
    await pumpEventQueue();
    expect(backend.calls('getSuggestedSongs'), before);

    await container.read(catalogueViewModelProvider.notifier).refresh();
    await ids();
    expect(backend.calls('getSuggestedSongs'), before + 1);
  });

  test('asks again when the history is cleared', () async {
    await login();
    container.read(historyRepositoryProvider.notifier).add('s1');
    await ids();
    final before = backend.calls('getSuggestedSongs');
    container.read(historyRepositoryProvider.notifier).clear();
    await ids();
    expect(backend.calls('getSuggestedSongs'), before + 1);
  });
}
