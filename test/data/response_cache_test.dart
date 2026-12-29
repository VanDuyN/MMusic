import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/services/response_cache.dart';

void main() {
  late Directory directory;
  late FileResponseCache cache;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('mmusic_cache');
    addTearDown(() => directory.deleteSync(recursive: true));
    cache = FileResponseCache(() async => Directory('${directory.path}/new'));
  });

  test('gives back what was written last', () async {
    await cache.write('songs', {'success': <Object>[]});
    await cache.write('songs', {
      'success': ['Đường'],
    });
    expect(await cache.read('songs'), {
      'success': ['Đường'],
    });
    expect(await cache.read('albums'), isNull);
  });

  test('keeps the tag of the answer that was written last', () async {
    expect(await cache.tagOf('songs'), isNull);
    await cache.write('songs', {}, tag: 'W/"1"');
    expect(await cache.tagOf('songs'), 'W/"1"');
    await cache.write('songs', {});
    expect(await cache.tagOf('songs'), isNull);
  });

  test('takes a damaged file for a missing one', () async {
    await cache.write('songs', {});
    for (final text in ['', '{"success": [', '[1]']) {
      File('${directory.path}/new/songs.json').writeAsStringSync(text);
      expect(await cache.read('songs'), isNull, reason: text);
    }
  });

  test('does without a directory it cannot have', () async {
    final broken = FileResponseCache(
      () => throw const FileSystemException('No space'),
    );
    await broken.write('songs', {});
    expect(await broken.read('songs'), isNull);
    expect(await broken.tagOf('songs'), isNull);
  });
}
