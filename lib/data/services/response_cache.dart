import 'dart:convert';
import 'dart:io';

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

  Future<void> write(String name, Map<String, dynamic> body);
}

/// One JSON file per answer. The system may delete them when space is short.
class FileResponseCache implements ResponseCache {
  FileResponseCache(this._directory);

  final Future<Directory> Function() _directory;

  @override
  Future<Map<String, dynamic>?> read(String name) async {
    try {
      final file = File('${(await _directory()).path}/$name.json');
      if (!file.existsSync()) return null;
      final body = jsonDecode(await file.readAsString());
      return body is Map<String, dynamic> ? body : null;
    } catch (error) {
      _log.warning('Could not read the saved $name', error);
      return null;
    }
  }

  @override
  Future<void> write(String name, Map<String, dynamic> body) async {
    try {
      final directory = await _directory();
      await directory.create(recursive: true);
      // Renamed when complete, so that a crash never leaves half a file.
      final part = File('${directory.path}/$name.part');
      await part.writeAsString(jsonEncode(body), flush: true);
      await part.rename('${directory.path}/$name.json');
    } catch (error) {
      _log.warning('Could not save $name', error);
    }
  }
}
