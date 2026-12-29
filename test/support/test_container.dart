import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mmusic/data/services/api_client.dart';
import 'package:mmusic/data/services/response_cache.dart';
import 'package:mmusic/data/services/session_store.dart';

import 'fake_backend.dart';
import 'memory_response_cache.dart';
import 'memory_session_store.dart';

/// The app's providers with the server and the token store replaced. Disposed
/// with the test.
ProviderContainer testContainer({
  required FakeBackend backend,
  MemorySessionStore? store,
  MemoryResponseCache? cache,
  List<Override> overrides = const [],
}) => ProviderContainer.test(
  retry: (_, _) => null,
  overrides: [
    apiClientProvider.overrideWithValue(backend.api),
    responseCacheProvider.overrideWithValue(cache ?? MemoryResponseCache()),
    sessionStoreProvider.overrideWithValue(store ?? MemorySessionStore()),
    ...overrides,
  ],
);
