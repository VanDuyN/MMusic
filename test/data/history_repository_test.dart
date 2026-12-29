import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:mmusic/data/services/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences preferences;
  late ProviderContainer container;
  late HistoryRepository history;

  ProviderContainer start() => ProviderContainer.test(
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
}
