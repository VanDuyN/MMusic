import 'package:mmusic/data/services/response_cache.dart';

class MemoryResponseCache implements ResponseCache {
  final Map<String, Map<String, dynamic>> bodies = {};
  final Map<String, String> tags = {};

  @override
  Future<Map<String, dynamic>?> read(String name) async => bodies[name];

  @override
  Future<String?> tagOf(String name) async => tags[name];

  @override
  Future<void> write(
    String name,
    Map<String, dynamic> body, {
    String? tag,
  }) async {
    bodies[name] = body;
    tag == null ? tags.remove(name) : tags[name] = tag;
  }
}
