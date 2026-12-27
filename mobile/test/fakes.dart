import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:snip/repo/token_store.dart';

class MemoryTokens implements TokenStore {
  MemoryTokens([this.token]);
  String? token;

  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String token) async => this.token = token;
  @override
  Future<void> clear() async => token = null;
}

typedef Answer = FutureOr<ResponseBody> Function(RequestOptions request);

/// A server in memory. Keeps every request for the test to look at.
class FakeServer implements HttpClientAdapter {
  FakeServer(this.answer);
  Answer answer;
  final requests = <RequestOptions>[];

  Iterable<String> get paths =>
      requests.map((request) => request.uri.path.replaceFirst('/api/', ''));

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return answer(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody json(
  Object? data, {
  int status = 200,
  String? refresh,
}) => ResponseBody.fromString(
  data == null ? '' : jsonEncode(data),
  status,
  headers: {
    'content-type': ['application/json'],
    if (refresh != null)
      'set-cookie': [
        'refresh=$refresh; Path=/api/; Max-Age=2592000; HttpOnly; SameSite=Strict',
      ],
  },
);

ResponseBody session(String access, String refresh) => json({
  'accessToken': access,
  'email': 'person@example.org',
}, refresh: refresh);

ResponseBody problem(int status, String message) =>
    json({'error': message}, status: status);
