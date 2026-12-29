enum ApiErrorKind {
  /// The server could not be reached.
  network,

  /// The server did not answer in time.
  timeout,

  /// 401: wrong credentials, or a missing or expired token.
  unauthorized,

  /// 404.
  notFound,

  /// 409, for example an email address that is already registered.
  conflict,

  /// 429.
  rateLimited,

  /// Any other 4xx: the server refused the request.
  rejected,

  /// 5xx.
  server,

  /// A success status with a body that is not what the app expects.
  badResponse,
}

class ApiException implements Exception {
  const ApiException(this.kind, {this.statusCode, this.message});

  factory ApiException.fromStatus(int statusCode, {String? message}) {
    final kind = switch (statusCode) {
      401 => ApiErrorKind.unauthorized,
      404 => ApiErrorKind.notFound,
      409 => ApiErrorKind.conflict,
      429 => ApiErrorKind.rateLimited,
      >= 500 => ApiErrorKind.server,
      _ => ApiErrorKind.rejected,
    };
    return ApiException(kind, statusCode: statusCode, message: message);
  }

  final ApiErrorKind kind;
  final int? statusCode;

  /// The server's own message, meant for logs. The UI shows its own text.
  final String? message;

  @override
  String toString() => 'ApiException(${kind.name}, $statusCode, $message)';
}
