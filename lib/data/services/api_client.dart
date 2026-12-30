import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/config/app_config.dart';
import 'package:mmusic/data/api_exception.dart';
import 'package:mmusic/data/services/api_interceptors.dart';

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(baseUrl: AppConfig.apiBaseUrl),
);

/// JSON over HTTP. Every failure leaves this class as an [ApiException].
class ApiClient {
  ApiClient({
    required String baseUrl,
    HttpClientAdapter? adapter,
    this._timeout = const Duration(seconds: 12),
    Duration retryDelay = const Duration(milliseconds: 400),
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           contentType: 'application/json',
           // The API never redirects, and the token must not follow one.
           followRedirects: false,
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
    _dio.interceptors.addAll([
      RequestLogInterceptor(),
      SessionInterceptor(
        token: () => token,
        onTokenRejected: () => onTokenRejected?.call(),
      ),
      RetryInterceptor(_dio, delay: retryDelay),
    ]);
  }

  final Dio _dio;

  /// For the whole call, retries included.
  final Duration _timeout;

  /// Bearer token sent with every request while set.
  String? token;

  /// Called when the server rejects [token], so the session can be ended.
  void Function()? onTokenRejected;

  /// A caller that kept an earlier answer gives the [tag] that came with it.
  /// The body is null when that answer is still the current one.
  Future<({Map<String, dynamic>? body, String? tag})> get(
    String path, {
    String? tag,
    Map<String, Object>? query,
  }) async {
    final response = await _request(
      path,
      Options(
        method: 'GET',
        extra: RetryInterceptor.allowed,
        headers: {'if-none-match': ?tag},
        validateStatus: (status) =>
            status != null &&
            (status >= 200 && status < 300 || status == 304 && tag != null),
      ),
      query: query,
    );
    return (
      body: response.statusCode == 304 ? null : _bodyOf(response),
      tag: response.headers.value('etag'),
    );
  }

  /// Set [idempotent] when sending the request twice does no harm, which lets
  /// it be retried. The API uses POST for some reads as well. With [token] the
  /// request speaks for that session instead of the current one.
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    bool idempotent = false,
    String? token,
  }) async => _bodyOf(
    await _request(
      path,
      Options(
        method: 'POST',
        extra: {
          if (idempotent) ...RetryInterceptor.allowed,
          SessionInterceptor.ownToken: ?token,
        },
      ),
      body: body,
    ),
  );

  static Map<String, dynamic> _bodyOf(Response<Object?> response) {
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    throw ApiException(
      ApiErrorKind.badResponse,
      statusCode: response.statusCode,
    );
  }

  Future<Response<Object?>> _request(
    String path,
    Options options, {
    Map<String, dynamic>? body,
    Map<String, Object>? query,
  }) async {
    final cancel = CancelToken();
    try {
      return await _dio
          .request<Object?>(
            path,
            data: body,
            queryParameters: query,
            options: options,
            cancelToken: cancel,
          )
          .timeout(_timeout);
    } on TimeoutException {
      cancel.cancel();
      throw const ApiException(ApiErrorKind.timeout);
    } on DioException catch (error) {
      throw _translate(error);
    }
  }

  static ApiException _translate(DioException error) {
    final response = error.response;
    if (error.type == DioExceptionType.badResponse && response != null) {
      final body = response.data;
      final message = body is Map<String, dynamic> ? body['success'] : null;
      return ApiException.fromStatus(
        response.statusCode ?? 0,
        message: message is String ? message : null,
      );
    }
    if (error.error is FormatException) {
      return ApiException(
        ApiErrorKind.badResponse,
        statusCode: response?.statusCode,
      );
    }
    return ApiException(ApiErrorKind.network, message: '${error.error}');
  }
}
