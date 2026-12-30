import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/models/lyrics.dart';

void main() {
  LyricLine line(int milliseconds, String words) =>
      (time: Duration(milliseconds: milliseconds), words: words);

  test('reads the time of every line', () {
    expect(
      parseSyncedLyrics(
        '[00:01.5]Một\n[00:02.25] Hai \r\n[1:03.125]Ba\n[02:00]Bốn',
      ),
      [
        line(1500, 'Một'),
        line(2250, 'Hai'),
        line(63125, 'Ba'),
        line(120000, 'Bốn'),
      ],
    );
  });

  test('puts a repeated line where it is sung', () {
    expect(parseSyncedLyrics('[00:01.00][00:09.00]Điệp khúc\n[00:05.00]Lời'), [
      line(1000, 'Điệp khúc'),
      line(5000, 'Lời'),
      line(9000, 'Điệp khúc'),
    ]);
  });

  test('keeps pauses and leaves out what has no time', () {
    expect(
      parseSyncedLyrics('[ar: Ai đó]\n\nKhông giờ\n[00:01.00]Một\n[00:04.00]'),
      [line(1000, 'Một'), line(4000, '')],
    );
    expect(parseSyncedLyrics('Chỉ có chữ'), isEmpty);
    expect(parseSyncedLyrics(''), isEmpty);
  });

  test('moves the lines by the offset, not before the start', () {
    expect(parseSyncedLyrics('[offset:+500]\n[00:00.20]Một\n[00:02.00]Hai'), [
      line(0, 'Một'),
      line(1500, 'Hai'),
    ]);
    expect(parseSyncedLyrics('[offset:-500]\n[00:01.00]Một'), [
      line(1500, 'Một'),
    ]);
  });

  test('finds the line that is sung', () {
    final lines = [line(1000, 'Một'), line(2000, 'Hai')];
    int at(int milliseconds) =>
        lyricLineAt(lines, Duration(milliseconds: milliseconds));
    expect([at(0), at(1000), at(1999), at(2000), at(99000)], [-1, 0, 0, 1, 1]);
    expect(lyricLineAt([], Duration.zero), -1);
  });
}
