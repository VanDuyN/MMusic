import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mmusic/data/services/api_exception.dart';

import '../support/fake_backend.dart';

Matcher throwsApi(ApiErrorKind kind) =>
    throwsA(isA<ApiException>().having((e) => e.kind, 'kind', kind));

void main() {
  test('sends the bearer token only while one is set', () async {
    final backend = FakeBackend({
      'x': (_) => json({'status': true}),
    });
    await backend.api.get('x');
    backend.api.token = 'abc';
    await backend.api.get('x');

    expect(backend.requests[0].headers, isNot(contains('Authorization')));
    expect(backend.requests[1].headers['Authorization'], 'Bearer abc');
  });

  test('decodes UTF-8 even when the server names no charset', () async {
    final backend = FakeBackend({
      'x': (_) => json({'name': 'Nghệ sĩ'}),
    });
    expect((await backend.api.get('x'))['name'], 'Nghệ sĩ');
  });

  test('maps failures to kinds the UI can explain', () async {
    final backend = FakeBackend({
      'timeout': (_) => Completer<http.Response>().future,
      'offline': (_) => throw http.ClientException('Connection refused'),
      'html': (_) => http.Response('<html>', 200),
      for (final status in [400, 401, 404, 409, 429, 502])
        '$status': (_) =>
            json({'status': false, 'success': 'no'}, status: status),
    });
    Future<void> expectKind(String path, ApiErrorKind kind) =>
        expectLater(backend.api.get(path), throwsApi(kind));

    await expectKind('timeout', ApiErrorKind.timeout);
    await expectKind('offline', ApiErrorKind.network);
    await expectKind('html', ApiErrorKind.badResponse);
    await expectKind('400', ApiErrorKind.rejected);
    await expectKind('401', ApiErrorKind.unauthorized);
    await expectKind('404', ApiErrorKind.notFound);
    await expectKind('409', ApiErrorKind.conflict);
    await expectKind('429', ApiErrorKind.rateLimited);
    await expectKind('502', ApiErrorKind.server);
  });

  test('reports a rejected token, but not a failed login', () async {
    final backend = FakeBackend({'x': (_) => json({}, status: 401)});
    var rejected = 0;
    backend.api.onTokenRejected = () => rejected++;

    await expectLater(backend.api.get('x'), throwsA(anything));
    expect(rejected, 0);
    backend.api.token = 'abc';
    await expectLater(backend.api.get('x'), throwsA(anything));
    expect(rejected, 1);
  });
}
