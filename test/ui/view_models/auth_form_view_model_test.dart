import 'package:flutter_test/flutter_test.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/ui/features/auth/view_model/auth_form_view_model.dart';

import '../../support/fake_backend.dart';
import '../../support/test_container.dart';

void main() {
  Map<String, Handler> handlers({int registerStatus = 201, int login = 200}) =>
      {
        'register': (_) => json({'status': true}, status: registerStatus),
        'login': (_) =>
            json({'status': true, 'token': fakeToken('a@b.c')}, status: login),
        'getDataUser': (_) => json({
          'status': true,
          'data': {'email': 'a@b.c', 'name': 'An'},
        }),
      };

  Future<bool> register(AuthFormViewModel form) =>
      form.register(name: 'An', email: 'a@b.c', password: 'irrelevant');

  test('is busy from sending until the answer', () async {
    final container = testContainer(backend: FakeBackend(handlers()));
    final states = <bool>[];
    container.listen(authFormViewModelProvider, (_, busy) => states.add(busy));

    expect(
      await register(container.read(authFormViewModelProvider.notifier)),
      isTrue,
    );
    expect(states, [true, false]);
    expect(container.read(authRepositoryProvider).user?.name, 'An');
  });

  test('tells an account without a login from no account', () async {
    var container = testContainer(backend: FakeBackend(handlers(login: 500)));
    container.listen(authFormViewModelProvider, (_, _) {});
    expect(
      await register(container.read(authFormViewModelProvider.notifier)),
      isFalse,
    );

    container = testContainer(
      backend: FakeBackend(handlers(registerStatus: 409)),
    );
    container.listen(authFormViewModelProvider, (_, _) {});
    await expectLater(
      register(container.read(authFormViewModelProvider.notifier)),
      throwsA(
        isA<ApiException>().having(
          (e) => e.kind,
          'kind',
          ApiErrorKind.conflict,
        ),
      ),
    );
    expect(container.read(authFormViewModelProvider), isFalse);
  });
}
