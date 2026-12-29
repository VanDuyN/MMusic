import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mmusic/data/services/api_client.dart';

typedef Handler = FutureOr<http.Response> Function(http.Request request);

/// Answers requests by path, without a network, and records them.
class FakeBackend {
  FakeBackend([Map<String, Handler>? handlers]) : handlers = {...?handlers};

  final Map<String, Handler> handlers;
  final List<http.Request> requests = [];

  late final ApiClient api = ApiClient(
    baseUrl: 'http://backend.test/',
    timeout: const Duration(milliseconds: 50),
    client: MockClient((request) async {
      requests.add(request);
      final handler = handlers[request.url.path.substring(1)];
      return handler == null
          ? json({'status': false}, status: 404)
          : await handler(request);
    }),
  );

  int calls(String path) =>
      requests.where((request) => request.url.path == '/$path').length;
}

http.Response json(Object? body, {int status = 200}) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  status,
  headers: {'content-type': 'application/json'},
);

Map<String, dynamic> bodyOf(http.Request request) =>
    jsonDecode(request.body) as Map<String, dynamic>;

/// An unsigned token shaped like the backend's; the app never checks the
/// signature.
String fakeToken(String email, {Duration validFor = const Duration(hours: 1)}) {
  String part(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  final expiry = DateTime.now().add(validFor).millisecondsSinceEpoch ~/ 1000;
  return [
    part({'alg': 'none'}),
    part({'email': email, 'exp': expiry}),
    'signature',
  ].join('.');
}
