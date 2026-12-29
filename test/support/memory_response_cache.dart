import 'package:mmusic/data/services/response_cache.dart';

class MemoryResponseCache implements ResponseCache {
  final Map<String, Map<String, dynamic>> bodies = {};

  @override
  Future<Map<String, dynamic>?> read(String name) async => bodies[name];

  @override
  Future<void> write(String name, Map<String, dynamic> body) async =>
      bodies[name] = body;
}
