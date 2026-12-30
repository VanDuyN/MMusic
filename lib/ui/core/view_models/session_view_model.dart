import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/session.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/favourites_repository.dart';
import 'package:mmusic/data/repositories/history_repository.dart';

final sessionViewModelProvider = NotifierProvider<SessionViewModel, Session>(
  SessionViewModel.new,
);

/// Who is logged in, for every screen that shows or needs it.
class SessionViewModel extends Notifier<Session> {
  @override
  Session build() => ref.watch(authRepositoryProvider);

  Future<void> logout() => ref.read(authRepositoryProvider.notifier).logout();

  /// Call when the user comes back to the app: prolongs the session, brings
  /// in what other devices played, and loads the favourites if that failed
  /// before, so that the hearts are right again.
  Future<void> catchUp() async {
    final favourites = ref.read(favouritesRepositoryProvider);
    await Future.wait([
      ref.read(authRepositoryProvider.notifier).renewIfOld(),
      ref.read(historyRepositoryProvider.notifier).sync(),
      if (favourites.error != null)
        ref.read(favouritesRepositoryProvider.notifier).load(),
    ]);
  }

  /// Call once the user has been told that the session ended.
  void acknowledgeExpiry() =>
      ref.read(authRepositoryProvider.notifier).acknowledgeExpiry();
}
