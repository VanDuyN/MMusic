import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';

final profileViewModelProvider =
    NotifierProvider.autoDispose<ProfileViewModel, AsyncValue<void>>(
      ProfileViewModel.new,
    );

/// Changes the name on the account. The state is how the last change went.
class ProfileViewModel extends Notifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  /// Returns whether the name was saved; if not, the state holds the error.
  Future<bool> rename(String name) async {
    if (state.isLoading) return false;
    final auth = ref.read(authRepositoryProvider.notifier);
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => auth.rename(name));
    if (ref.mounted) state = result;
    return !result.hasError;
  }
}
