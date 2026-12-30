import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/models/listening_history.dart';

void main() {
  ListeningHistory history(Map<String, int> times, {int clearedAt = 0}) =>
      ListeningHistory([
        for (final MapEntry(:key, :value) in times.entries)
          (id: key, playedAt: value),
      ], clearedAt: clearedAt);

  test('sorts by time and keeps the later play of a song', () {
    final both = history({'a': 10, 'b': 20})
        .withEntries([(id: 'a', playedAt: 30), (id: 'b', playedAt: 5)]);
    expect(both.songIds, ['a', 'b']);
    expect(both.entries.first.playedAt, 30);
  });

  test('a play comes first even when the clock is behind', () {
    expect(history({'a': 100}).played('b', now: 50).songIds, ['b', 'a']);
    final cleared = history({'a': 100}).cleared(now: 50);
    expect(cleared.songIds, isEmpty);
    expect(cleared.played('b', now: 60).songIds, ['b']);
  });

  test('nothing from before the clearing comes back', () {
    final merged = history({'c': 40}).afterSync(
      sent: ListeningHistory.empty,
      answer: history({'b': 35}, clearedAt: 30),
    );
    expect(merged.songIds, ['c', 'b']);
    final later = history(
      {},
      clearedAt: 60,
    ).afterSync(sent: history({'b': 35}), answer: history({'b': 35}));
    expect(later.songIds, isEmpty);
    expect(later.clearedAt, 60);
  });

  test('takes the answer, plus what was played while waiting', () {
    final sent = history({'gone': 10, 'a': 20});
    final merged = sent
        .played('b', now: 30)
        .afterSync(sent: sent, answer: history({'a': 20, 'other': 25}));
    expect(merged.songIds, ['b', 'other', 'a']);
  });

  test('reads what it writes, and refuses anything else', () {
    final written = jsonEncode(history({'a': 10}, clearedAt: 5).toJson());
    final read = ListeningHistory.fromJson(jsonDecode(written));
    expect(read.entries, [(id: 'a', playedAt: 10)]);
    expect(read.clearedAt, 5);
    for (final odd in <Object?>[
      null,
      'x',
      <Object>[],
      {'entries': 1, 'clearedAt': 0},
      {'entries': <Object>[], 'clearedAt': '0'},
      {
        'entries': [
          {'id': 1, 'playedAt': 2},
        ],
        'clearedAt': 0,
      },
    ]) {
      expect(
        () => ListeningHistory.fromJson(odd),
        throwsFormatException,
        reason: '$odd',
      );
    }
  });
}
