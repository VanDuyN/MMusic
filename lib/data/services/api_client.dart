import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mmusic/data/services/api_exception.dart';

/// JSON over HTTP. Every failure leaves this class as an [ApiException].
class ApiClient {
  ApiClient({
    required this._client,
    required String baseUrl,
    this._timeout = const Duration(seconds: 12),
  }) : _baseUri = Uri.parse(baseUrl);

  final http.Client _client;
  final Uri _baseUri;
  final Duration _timeout;

  /// Bearer token sent with every request while set.
  String? token;

  /// Called when the server rejects [token], so the session can be ended.
  void Function()? onTokenRejected;

  Future<Map<String, dynamic>> get(String path) =>
      _send((uri, headers) => _client.get(uri, headers: headers), path);

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) =>
      _send(
        (uri, headers) =>
            _client.post(uri, headers: headers, body: jsonEncode(body)),
        path,
      );

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function(Uri uri, Map<String, String> headers) send,
    String path,
  ) async {
    final sentToken = token;
    final http.Response response;
    try {
      response = await send(_baseUri.resolve(path), {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (sentToken != null) 'Authorization': 'Bearer $sentToken',
      }).timeout(_timeout);
    } on TimeoutException {
      throw const ApiException(ApiErrorKind.timeout);
    } on Exception catch (error) {
      // SocketException, HandshakeException and http.ClientException alike.
      throw ApiException(ApiErrorKind.network, message: '$error');
    }

    final body = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode == 401 &&
          sentToken != null &&
          sentToken == token) {
        onTokenRejected?.call();
      }
      final message = body?['success'];
      throw ApiException.fromStatus(
        response.statusCode,
        message: message is String ? message : null,
      );
    }
    if (body == null) {
      throw ApiException(
        ApiErrorKind.badResponse,
        statusCode: response.statusCode,
      );
    }
    return body;
  }

  static Map<String, dynamic>? _decode(http.Response response) {
    try {
      // bodyBytes: without a charset header, `body` would decode as Latin-1
      // and mangle Vietnamese text.
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}
