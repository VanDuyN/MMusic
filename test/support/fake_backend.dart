import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:mmusic/data/services/api_client.dart';

typedef Handler = FutureOr<ResponseBody> Function(RequestOptions request);

/// Answers requests by path, without a network, and records them.
class FakeBackend implements HttpClientAdapter {
  FakeBackend([Map<String, Handler>? handlers]) : handlers = {...?handlers};

  final Map<String, Handler> handlers;
  final List<RequestOptions> requests = [];

  late final ApiClient api = ApiClient(
    baseUrl: 'http://backend.test/',
    timeout: const Duration(seconds: 2),
    retryDelay: Duration.zero,
    adapter: this,
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    // A copy: a retry sends the same options object again.
    requests.add(options.copyWith());
    final handler = handlers[options.uri.path.substring(1)];
    return handler == null
        ? json({'status': false}, status: 404)
        : await handler(options);
  }

  @override
  void close({bool force = false}) {}

  int calls(String path) =>
      requests.where((request) => request.uri.path == '/$path').length;
}

ResponseBody json(Object? body, {int status = 200}) =>
    text(jsonEncode(body), status: status);

ResponseBody text(
  String body, {
  int status = 200,
  String type = 'application/json',
}) => ResponseBody.fromBytes(
  utf8.encode(body),
  status,
  headers: {
    'content-type': [type],
  },
);

/// What a dropped connection looks like.
Never offline(RequestOptions _) =>
    throw const SocketException('Connection refused');

Map<String, dynamic> bodyOf(RequestOptions request) =>
    request.data as Map<String, dynamic>;

/// An unsigned token shaped like the backend's; the app never checks the
/// signature.
String fakeToken(
  String email, {
  Duration validFor = const Duration(hours: 1),
  Duration age = Duration.zero,
}) {
  String part(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  final expiry = DateTime.now().add(validFor).millisecondsSinceEpoch ~/ 1000;
  final issued = DateTime.now().subtract(age).millisecondsSinceEpoch ~/ 1000;
  return [
    part({'alg': 'none'}),
    part({'email': email, 'iat': issued, 'exp': expiry}),
    'signature',
  ].join('.');
}
