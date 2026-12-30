import 'dart:async';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';

/// No picture ever arrives.
class SlowPictures extends Fake implements BaseCacheManager {
  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) => StreamController<FileResponse>().stream;
}

/// Stands in for the image cache, which needs plugins: no picture exists.
class NoPictures extends Fake implements BaseCacheManager {
  final asked = <String>[];

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    asked.add(url);
    return Stream.error(const HttpExceptionWithStatus(404, 'Not found'));
  }
}
