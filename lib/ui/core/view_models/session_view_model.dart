import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/models/session.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';

final sessionViewModelProvider = NotifierProvider<SessionViewModel, Session>(
  SessionViewModel.new,
);

/// Who is logged in, for every screen that shows or needs it.
class SessionViewModel extends Notifier<Session> {
  @override
  Session build() => ref.watch(authRepositoryProvider);

  Future<void> logout() => ref.read(authRepositoryProvider.notifier).logout();

  /// Call once the user has been told that the session ended.
  void acknowledgeExpiry() =>
      ref.read(authRepositoryProvider.notifier).acknowledgeExpiry();
}
