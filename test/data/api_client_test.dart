import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:mmusic/config/logging.dart';
import 'package:mmusic/data/api_exception.dart';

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
    expect((await backend.api.get('x')).body?['name'], 'Nghệ sĩ');
  });

  test('maps failures to kinds the UI can explain', () async {
    final backend = FakeBackend({
      'timeout': (_) => Completer<ResponseBody>().future,
      'offline': offline,
      'html': (_) => text('<html>', type: 'text/html'),
      'broken': (_) => text('{"status":'),
      'list': (_) => json([1]),
      for (final status in [400, 401, 404, 409, 429, 502])
        '$status': (_) =>
            json({'status': false, 'success': 'no'}, status: status),
    });
    Future<void> expectKind(String path, ApiErrorKind kind) =>
        expectLater(backend.api.get(path), throwsApi(kind));

    await expectKind('timeout', ApiErrorKind.timeout);
    await expectKind('offline', ApiErrorKind.network);
    await expectKind('html', ApiErrorKind.badResponse);
    await expectKind('broken', ApiErrorKind.badResponse);
    await expectKind('list', ApiErrorKind.badResponse);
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

  test('ignores a rejection of a token that has been replaced', () async {
    final answer = Completer<ResponseBody>();
    final backend = FakeBackend({'x': (_) => answer.future});
    var rejected = 0;
    backend.api
      ..onTokenRejected = (() => rejected++)
      ..token = 'old';
    final call = expectLater(backend.api.get('x'), throwsA(anything));
    await pumpEventQueue();
    backend.api.token = 'new';
    answer.complete(json({}, status: 401));
    await call;
    expect(rejected, 0);
  });

  group('retry', () {
    /// Fails [failures] times, then answers.
    FakeBackend flaky(int failures, Handler failure) {
      late final FakeBackend backend;
      return backend = FakeBackend({
        'x': (request) => backend.calls('x') <= failures
            ? failure(request)
            : json({'status': true}),
      });
    }

    ResponseBody unavailable(_) => json({}, status: 503);

    test('repeats a read after a dropped connection or a 503', () async {
      for (final failure in [offline, unavailable]) {
        final backend = flaky(2, failure);
        expect((await backend.api.get('x')).body, {'status': true});
        expect(backend.calls('x'), 3);
      }
    });

    test('gives up after two retries with the original reason', () async {
      final backend = flaky(9, offline);
      await expectLater(backend.api.get('x'), throwsApi(ApiErrorKind.network));
      expect(backend.calls('x'), 3);
    });

    test('repeats a POST only when told that it is safe', () async {
      final once = flaky(1, unavailable);
      await expectLater(once.api.post('x', {}), throwsApi(ApiErrorKind.server));
      expect(once.calls('x'), 1);

      final safe = flaky(1, unavailable);
      await safe.api.post('x', {'id': '1'}, idempotent: true);
      expect(bodyOf(safe.requests.last), {'id': '1'});
    });

    test('does not repeat an answer that would stay the same', () async {
      for (final status in [400, 401, 404, 500]) {
        final backend = flaky(1, (_) => json({}, status: status));
        await expectLater(backend.api.get('x'), throwsA(anything));
        expect(backend.calls('x'), 1);
      }
    });

    test('reports a rejected token once when a retry meets it', () async {
      late final FakeBackend backend;
      backend = FakeBackend({
        'x': (_) => json({}, status: backend.calls('x') == 1 ? 503 : 401),
      });
      var rejected = 0;
      backend.api
        ..onTokenRejected = (() => rejected++)
        ..token = 'abc';
      await expectLater(backend.api.get('x'), throwsA(anything));
      expect(rejected, 1);
    });
  });

  test('logs the path and status, but no token, password or email', () async {
    final backend = FakeBackend({
      'login': (_) => json({'success': 'wrong secret'}, status: 401),
      'x': (_) => json({'status': true}),
    });
    backend.api.token = 'secret-token';
    final lines = <String>[];
    final previous = Logger.root.level;
    Logger.root.level = Level.ALL;
    final subscription = Logger.root.onRecord.listen(
      (record) => lines.add(formatRecord(record)),
    );
    addTearDown(() {
      Logger.root.level = previous;
      return subscription.cancel();
    });

    await backend.api.get('x');
    await expectLater(
      backend.api.post('login', {'email': 'secret@a.b', 'password': 'secret'}),
      throwsApi(ApiErrorKind.unauthorized),
    );
    expect(lines, ['[FINE] api: GET x 200', '[INFO] api: POST login 401']);
  });
}
