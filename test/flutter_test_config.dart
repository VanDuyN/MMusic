import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';

import 'support/no_pictures.dart';

/// Runs before every test file.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  CachedNetworkImageProvider.defaultCacheManager = NoPictures();
  await testMain();
}
