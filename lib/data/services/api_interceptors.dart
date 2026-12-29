import 'dart:io';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';

/// Adds the bearer token and reports a 401 that rejects it.
class SessionInterceptor extends Interceptor {
  SessionInterceptor({required this._token, required this._onTokenRejected});

  final String? Function() _token;
  final void Function() _onTokenRejected;

  /// Put a token here in [Options.extra] to send it instead of the current one.
  static const ownToken = 'ownToken';

  static const _sentToken = 'sentToken';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = options.extra[ownToken] as String? ?? _token();
    options.extra[_sentToken] = token;
    if (token == null) {
      options.headers.remove('Authorization');
    } else {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final sent = err.requestOptions.extra[_sentToken];
    // A late answer to a request of an earlier session must not end this one,
    // and a 401 without a token is only a failed login.
    if (err.response?.statusCode == 401 && sent != null && sent == _token()) {
      _onTokenRejected();
    }
    handler.next(err);
  }
}

/// Repeats a request that never reached the server, or met a gateway without
/// one, if the caller said that repeating it is harmless.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio, {required this._delay});

  final Dio _dio;

  /// Before the first retry; doubled for the next one.
  final Duration _delay;

  static const _retriesLeft = 'retriesLeft';

  /// Put in [Options.extra] to allow two retries.
  static const allowed = {_retriesLeft: 2};

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final left = options.extra[_retriesLeft];
    if (left is! int || left == 0 || !_isTransient(err)) {
      return handler.next(err);
    }
    await Future<void>.delayed(left == 2 ? _delay : _delay * 2);
    if (options.cancelToken?.isCancelled ?? false) return handler.next(err);
    options.extra[_retriesLeft] = left - 1;
    try {
      handler.resolve(await _dio.fetch<Object?>(options));
    } on DioException catch (error) {
      handler.next(error);
    }
  }

  static bool _isTransient(DioException error) =>
      error.type == DioExceptionType.connectionError ||
      error.error is IOException ||
      const {502, 503, 504}.contains(error.response?.statusCode);
}

/// One line per attempt. Never the headers or the body: they hold the token,
/// the password and the email.
class RequestLogInterceptor extends Interceptor {
  static final _log = Logger('api');

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    _log.fine('${_describe(response.requestOptions)} ${response.statusCode}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final outcome = err.response?.statusCode ?? err.type.name;
    _log.info('${_describe(err.requestOptions)} $outcome');
    handler.next(err);
  }

  static String _describe(RequestOptions options) =>
      '${options.method} ${options.path}';
}
