import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';

final authFormViewModelProvider =
    NotifierProvider.autoDispose<AuthFormViewModel, bool>(
      AuthFormViewModel.new,
    );

/// Sends the login and register forms. The state is whether a request is under
/// way.
class AuthFormViewModel extends Notifier<bool> {
  AuthRepository get _auth => ref.read(authRepositoryProvider.notifier);

  @override
  bool build() => false;

  /// Throws an [ApiException] when the login is refused or fails.
  Future<void> login({
    required String email,
    required String password,
    required bool remember,
  }) => _whileBusy(
    () => _auth.login(email: email, password: password, remember: remember),
  );

  /// Creates an account and logs in with it. Returns false when the account
  /// exists now but the login did not go through; throws an [ApiException] when
  /// no account was created.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) => _whileBusy(() async {
    final auth = _auth;
    await auth.register(name: name, email: email, password: password);
    try {
      await auth.login(email: email, password: password);
      return true;
    } on ApiException {
      return false;
    }
  });

  Future<T> _whileBusy<T>(Future<T> Function() action) async {
    state = true;
    try {
      return await action();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
