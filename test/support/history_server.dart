import 'package:dio/dio.dart';
import 'package:mmusic/data/models/listening_history.dart';

import 'fake_backend.dart';

/// Keeps one listening history for each account, as the backend does.
class HistoryServer {
  final Map<String, ListeningHistory> kept = {};

  ResponseBody call(RequestOptions request) {
    final body = bodyOf(request);
    final email = body['email'] as String;
    final sent = ListeningHistory.fromJson(body);
    final had = kept[email] ?? ListeningHistory.empty;
    final now = kept[email] = ListeningHistory(
      [...had.entries, ...sent.entries],
      clearedAt: sent.clearedAt > had.clearedAt
          ? sent.clearedAt
          : had.clearedAt,
    );
    return json({'status': true, 'success': now.toJson()});
  }
}
