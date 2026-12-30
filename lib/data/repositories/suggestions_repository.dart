import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/services/api_client.dart';

final suggestionsRepositoryProvider = Provider<SuggestionsRepository>(
  (ref) => SuggestionsRepository(ref.watch(apiClientProvider)),
);

/// Songs the server suggests to an account.
class SuggestionsRepository {
  SuggestionsRepository(this._api);

  final ApiClient _api;

  /// At most [limit] ids, the best first. The server goes by the history and
  /// favourites it has, so sync those before.
  Future<List<String>> songIds({
    required String email,
    required int limit,
  }) async {
    final body = await _api.post('getSuggestedSongs', {
      'email': email,
      'limit': limit,
    }, idempotent: true);
    final ids = body['success'];
    if (ids is! List) throw const ApiException(ApiErrorKind.badResponse);
    return [for (final id in ids) '$id'];
  }
}
