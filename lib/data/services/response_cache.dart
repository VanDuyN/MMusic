import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:mmusic/config/app_config.dart';
import 'package:path_provider/path_provider.dart';

final _log = Logger('cache');

final responseCacheProvider = Provider<ResponseCache>(
  (ref) => FileResponseCache(() async {
    final cache = await getApplicationCacheDirectory();
    // Another server has another catalogue.
    final server = Uri.encodeComponent(AppConfig.apiBaseUrl);
    return Directory('${cache.path}/responses/$server');
  }),
);

/// The last good answers of the server, for when it cannot be reached. Holds
/// public data only. It never fails: without a cache the app just needs the
/// network.
abstract interface class ResponseCache {
  Future<Map<String, dynamic>?> read(String name);

  /// The [tag] is what the server calls this version of the answer.
  Future<void> write(String name, Map<String, dynamic> body, {String? tag});

  /// The tag that the saved answer was written with.
  Future<String?> tagOf(String name);
}

/// One JSON file per answer. The system may delete them when space is short.
///
/// The JSON is read and written in another isolate: with thousands of songs it
/// would hold up the screen.
class FileResponseCache implements ResponseCache {
  FileResponseCache(this._directory);

  final Future<Directory> Function() _directory;

  @override
  Future<Map<String, dynamic>?> read(String name) async {
    try {
      final path = '${(await _directory()).path}/$name.json';
      return await Isolate.run(() => _readJson(path));
    } catch (error) {
      _log.warning('Could not read the saved $name', error);
      return null;
    }
  }

  @override
  Future<void> write(
    String name,
    Map<String, dynamic> body, {
    String? tag,
  }) async {
    try {
      final directory = await _directory();
      await directory.create(recursive: true);
      final path = '${directory.path}/$name';
      await Isolate.run(() => _writeJson(path, body, tag));
    } catch (error) {
      _log.warning('Could not save $name', error);
    }
  }

  @override
  Future<String?> tagOf(String name) async {
    try {
      final file = File('${(await _directory()).path}/$name.tag');
      return await file.exists() ? await file.readAsString() : null;
    } catch (error) {
      _log.warning('Could not read the tag of $name', error);
      return null;
    }
  }
}

// Outside the class, so that the other isolate is only sent what it needs.

Map<String, dynamic>? _readJson(String path) {
  final file = File(path);
  if (!file.existsSync()) return null;
  final body = jsonDecode(file.readAsStringSync());
  return body is Map<String, dynamic> ? body : null;
}

/// Renamed when complete, so that a crash never leaves half a file. The tag is
/// gone in the meantime, so that it never belongs to another body.
void _writeJson(String path, Map<String, dynamic> body, String? tag) {
  final tagFile = File('$path.tag');
  if (tagFile.existsSync()) tagFile.deleteSync();
  File('$path.part')
    ..writeAsStringSync(jsonEncode(body), flush: true)
    ..renameSync('$path.json');
  if (tag != null) tagFile.writeAsStringSync(tag, flush: true);
}
