import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';

/// Changes the name on the account, or throws an `ApiException`.
final renameProvider = Provider<Future<void> Function(String name)>(
  (ref) =>
      (name) => ref.read(authRepositoryProvider.notifier).rename(name),
);
