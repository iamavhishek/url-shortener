import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import '../models/account.dart';
import 'token_store.dart';

class ApiException implements Exception {
  const ApiException(this.message, this.status);

  final String message;

  /// The HTTP status, or 0 when the server could not be reached.
  final int status;

  @override
  String toString() => message;
}

/// Talks to the server and keeps the session alive. The access token lives in
/// memory for 15 minutes. The refresh token is replaced on every use.
class Api {
  Api(Uri server, this._tokens, {HttpClientAdapter? adapter})
    : _dio = Dio(
        BaseOptions(
          baseUrl: '$server/api/',
          connectTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          contentType: Headers.jsonContentType,
        ),
      ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final Dio _dio;
  final TokenStore _tokens;
  final _expired = StreamController<void>.broadcast();
  String? _access;
  Future<Account>? _refreshing;
  // A login or logout makes answers to earlier requests worthless.
  int _session = 0;

  /// Fires when the server no longer accepts this session.
  Stream<void> get expired => _expired.stream;

  /// Sends the form of [mode] `login` or `register`, and returns the account.
  Future<Account> signIn(String mode, Map<String, String> form) async {
    final response = await _send('POST', mode, form);
    _session++;
    return _keep(response);
  }

  /// Continues the saved session and returns its account, or null without one.
  Future<Account?> restore() async {
    if (await _tokens.read() == null) return null;
    try {
      return await _refresh();
    } on ApiException catch (error) {
      if (error.status == 401) return null;
      rethrow;
    }
  }

  Future<void> signOut() async {
    // Let a running token change finish, or its new token would stay valid.
    await _refreshing?.then((_) {}, onError: (_) {});
    final token = await _tokens.read();
    if (token != null) await _send('POST', 'logout', null, refresh: token);
    await _forget();
  }

  /// Sends a request and returns the decoded answer. Adds the access token when
  /// signed in, and renews it once if the server says it has expired. With
  /// [identify] the server also learns which session is asking.
  Future<dynamic> request(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool identify = false,
  }) async {
    final session = _session;
    final token = _access;
    try {
      final response = await _send(
        method,
        path,
        body,
        query: query,
        access: token,
        refresh: identify ? await _tokens.read() : null,
      );
      return response.data;
    } on ApiException catch (error) {
      if (error.status != 401 || token == null || session != _session) rethrow;
      if (token == _access) await _refresh();
      if (session != _session) rethrow;
      final response = await _send(
        method,
        path,
        body,
        query: query,
        access: _access,
        refresh: identify ? await _tokens.read() : null,
      );
      return response.data;
    }
  }

  /// Requests made at the same time share one token change.
  Future<Account> _refresh() =>
      _refreshing ??= _rotate().whenComplete(() => _refreshing = null);

  Future<Account> _rotate() async {
    final session = _session;
    final token = await _tokens.read();
    try {
      if (token == null) throw const ApiException('Please sign in again.', 401);
      final response = await _send('POST', 'refresh', null, refresh: token);
      if (session != _session) {
        throw const ApiException('Please try again.', 409);
      }
      return await _keep(response);
    } on ApiException catch (error) {
      if (error.status == 401 && session == _session) {
        await _forget();
        _expired.add(null);
      }
      rethrow;
    }
  }

  /// Stores both tokens of an answer and returns the account.
  Future<Account> _keep(Response<dynamic> response) async {
    final cookies = [
      for (final value in response.headers[HttpHeaders.setCookieHeader] ?? [])
        Cookie.fromSetCookieValue(value as String),
    ];
    final refresh = cookies
        .where((cookie) => cookie.name == 'refresh')
        .firstOrNull;
    if (refresh == null) throw const ApiException(_garbled, 0);
    final data = response.data as Map<String, dynamic>;
    final {'accessToken': String access} = data;
    final account = Account.fromJson(data);
    _access = access;
    await _tokens.write(refresh.value);
    return account;
  }

  Future<void> _forget() async {
    _session++;
    _access = null;
    await _tokens.clear();
  }

  static const _garbled =
      'The server gave an unexpected answer. Please try again.';

  Future<Response<dynamic>> _send(
    String method,
    String path,
    Object? body, {
    Map<String, dynamic>? query,
    String? access,
    String? refresh,
  }) async {
    final Response<dynamic> response;
    try {
      response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(
          method: method,
          headers: {
            if (access != null) 'Authorization': 'Bearer $access',
            if (refresh != null) 'Cookie': 'refresh=$refresh',
          },
        ),
      );
    } on DioException catch (error) {
      final answer = error.response;
      if (answer == null) {
        throw const ApiException(
          'Can’t reach Snip. Check your connection and try again.',
          0,
        );
      }
      // A proxy in between may answer with HTML.
      final message = switch (answer.data) {
        {'error': final String message} => message,
        _ => _garbled,
      };
      throw ApiException(message, answer.statusCode ?? 0);
    }
    final data = response.data;
    if (response.statusCode != 204 && data is! Map && data is! List) {
      throw const ApiException(_garbled, 0);
    }
    return response;
  }
}
