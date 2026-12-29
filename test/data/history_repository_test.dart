import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/repositories/history_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences preferences;
  late HistoryRepository history;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    history = HistoryRepository(preferences);
  });

  test('keeps the newest first and each song once', () {
    for (final id in ['1', '2', '1', '3']) {
      history.add(id);
    }
    expect(history.ids, ['3', '1', '2']);
  });

  test('adding the newest again changes nothing', () {
    history.add('1');
    var changes = 0;
    history.addListener(() => changes++);
    history.add('1');
    expect(changes, 0);
  });

  test('forgets the oldest beyond the limit', () {
    for (var i = 0; i <= HistoryRepository.maxLength; i++) {
      history.add('$i');
    }
    expect(history.ids, hasLength(HistoryRepository.maxLength));
    expect(history.ids, isNot(contains('0')));
  });

  test('survives a restart, and clear does too', () async {
    history.add('1');
    expect(HistoryRepository(preferences).ids, ['1']);

    history.clear();
    expect(HistoryRepository(preferences).ids, isEmpty);
  });
}
