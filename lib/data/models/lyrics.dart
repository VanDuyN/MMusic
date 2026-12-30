/// A line of lyrics and when it starts. Without words the singing pauses.
typedef LyricLine = ({Duration time, String words});

final _time = RegExp(r'\[(\d{1,3}):([0-5]?\d)(?:[.:](\d{1,3}))?\]');
final _offset = RegExp(r'^\s*\[offset:\s*([+-]?\d+)\s*\]', multiLine: true);

/// The lines of an LRC text in the order they are sung. Whatever has no time
/// is left out, so that a text without any gives an empty list.
List<LyricLine> parseSyncedLyrics(String text) {
  // Milliseconds; a positive one makes the words come earlier.
  final offset = int.tryParse(_offset.firstMatch(text)?[1] ?? '') ?? 0;
  final lines = <LyricLine>[];
  for (final line in text.split('\n')) {
    final times = <Duration>[];
    var rest = line.trim();
    for (
      var match = _time.matchAsPrefix(rest);
      match != null;
      match = _time.matchAsPrefix(rest)
    ) {
      final time = Duration(
        minutes: int.parse(match[1]!),
        seconds: int.parse(match[2]!),
        milliseconds: int.parse((match[3] ?? '').padRight(3, '0')) - offset,
      );
      times.add(time.isNegative ? Duration.zero : time);
      rest = rest.substring(match.end).trimLeft();
    }
    lines.addAll([for (final time in times) (time: time, words: rest)]);
  }
  // Lines of the same moment keep their order, which `sort` does not promise.
  final order = [for (final (index, line) in lines.indexed) (index, line)]
    ..sort((a, b) {
      final byTime = a.$2.time.compareTo(b.$2.time);
      return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
    });
  return [for (final (_, line) in order) line];
}

/// Index of the line sung at [position], or -1 before the first one.
int lyricLineAt(List<LyricLine> lines, Duration position) =>
    lines.lastIndexWhere((line) => line.time <= position);
