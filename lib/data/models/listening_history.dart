/// Which songs were played, and when each was played last. Immutable, latest
/// first, each song once.
///
/// Times are what makes the history of several devices one: the later play of a
/// song counts, and nothing from before the last clearing comes back.
class ListeningHistory {
  const ListeningHistory._(this.entries, this.clearedAt);

  factory ListeningHistory(Iterable<PlayedSong> entries, {int clearedAt = 0}) {
    final latest = <String, int>{};
    for (final (:id, :playedAt) in entries) {
      if (playedAt <= clearedAt || playedAt <= (latest[id] ?? 0)) continue;
      latest[id] = playedAt;
    }
    final sorted = [
      for (final MapEntry(:key, :value) in latest.entries)
        (id: key, playedAt: value),
    ]..sort((a, b) => b.playedAt.compareTo(a.playedAt));
    return ListeningHistory._(
      List.unmodifiable(sorted.take(maxLength)),
      clearedAt,
    );
  }

  /// Reads what [toJson] writes, which is also the answer of the server. Throws
  /// a [FormatException] for anything else.
  factory ListeningHistory.fromJson(Object? json) {
    if (json case {
      'entries': final List<dynamic> entries,
      'clearedAt': final int clearedAt,
    }) {
      return ListeningHistory([
        for (final entry in entries)
          if (entry case {'id': final String id, 'playedAt': final int playedAt}
              when id.isNotEmpty)
            (id: id, playedAt: playedAt)
          else
            throw const FormatException('Not an entry of a listening history'),
      ], clearedAt: clearedAt);
    }
    throw const FormatException('Not a listening history');
  }

  static const empty = ListeningHistory._([], 0);

  /// As many as the server keeps.
  static const maxLength = 50;

  final List<PlayedSong> entries;

  /// When the user last cleared the history, in milliseconds; 0 for never.
  final int clearedAt;

  List<String> get songIds => [for (final entry in entries) entry.id];

  Map<String, Object> toJson() => {
    'entries': [
      for (final (:id, :playedAt) in entries) {'id': id, 'playedAt': playedAt},
    ],
    'clearedAt': clearedAt,
  };

  /// With [songId] in front, also when the clock of this device is behind that
  /// of the device the other entries come from.
  ListeningHistory played(String songId, {required int now}) =>
      ListeningHistory([
        (id: songId, playedAt: _after(now)),
        ...entries,
      ], clearedAt: clearedAt);

  ListeningHistory cleared({required int now}) =>
      ListeningHistory([], clearedAt: _after(now));

  ListeningHistory withEntries(Iterable<PlayedSong> more) =>
      ListeningHistory([...entries, ...more], clearedAt: clearedAt);

  /// What the server made of [sent], with what happened here since it was sent.
  ListeningHistory afterSync({
    required ListeningHistory sent,
    required ListeningHistory answer,
  }) {
    final known = sent.entries.toSet();
    return ListeningHistory([
      ...answer.entries,
      ...entries.where((entry) => !known.contains(entry)),
    ], clearedAt: clearedAt > answer.clearedAt ? clearedAt : answer.clearedAt);
  }

  /// [now], or just after everything in here should that be later.
  int _after(int now) {
    final newest = entries.isEmpty ? 0 : entries.first.playedAt;
    final last = newest > clearedAt ? newest : clearedAt;
    return now > last ? now : last + 1;
  }
}

/// [playedAt] in milliseconds since 1970.
typedef PlayedSong = ({String id, int playedAt});
