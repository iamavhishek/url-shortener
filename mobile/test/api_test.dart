import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snip/models/account.dart';
import 'package:snip/repo/account_repo.dart';
import 'package:snip/repo/api.dart';

import 'fakes.dart';

final _server = Uri.parse('http://snip.test');

Matcher _fails(int status, [String? message]) => throwsA(
  isA<ApiException>()
      .having((error) => error.status, 'status', status)
      .having((error) => error.message, 'message', message ?? anything),
);

void main() {
  test(
    'signing in stores the refresh token and sends the access token',
    () async {
      final tokens = MemoryTokens();
      final server = FakeServer(
        (request) => request.path == 'login'
            ? session('access-1', 'refresh-1')
            : json([]),
      );
      final api = Api(_server, tokens, adapter: server);
      expect(
        await api.signIn('login', {
          'email': 'person@example.org',
          'password': 'long-password',
        }),
        const Account(email: 'person@example.org'),
      );
      expect(tokens.token, 'refresh-1');
      await api.request('GET', 'links');
      expect(server.requests.first.headers['Authorization'], isNull);
      expect(server.requests.last.headers['Authorization'], 'Bearer access-1');
      expect('${server.requests.last.uri}', 'http://snip.test/api/links');
    },
  );

  test('a wrong password shows the message of the server', () async {
    final tokens = MemoryTokens();
    final api = Api(
      _server,
      tokens,
      adapter: FakeServer((_) => problem(401, 'Incorrect email or password.')),
    );
    await expectLater(
      api.signIn('login', {
        'email': 'person@example.org',
        'password': 'wrong-password',
      }),
      _fails(401, 'Incorrect email or password.'),
    );
    expect(tokens.token, isNull);
  });

  test('requests at the same time share one token change', () async {
    final tokens = MemoryTokens('refresh-1');
    var renewals = 0;
    final server = FakeServer((request) async {
      if (request.path == 'refresh') {
        renewals++;
        expect(request.headers['Cookie'], 'refresh=${tokens.token}');
        await Future<void>.delayed(const Duration(milliseconds: 5));
        return session('access-$renewals', 'refresh-${renewals + 1}');
      }
      return request.headers['Authorization'] == 'Bearer access-1'
          ? problem(401, 'Please sign in again.')
          : json([]);
    });
    final api = Api(_server, tokens, adapter: server);
    await api.restore();
    // access-1 has expired by now.
    await Future.wait([
      api.request('GET', 'links'),
      api.request('GET', 'keys'),
      api.request('GET', 'analytics'),
    ]);
    expect(renewals, 2);
    expect(tokens.token, 'refresh-3');
  });

  test('a session the server ended is forgotten and announced', () async {
    final tokens = MemoryTokens();
    final server = FakeServer((_) => session('access-1', 'refresh-1'));
    final api = Api(_server, tokens, adapter: server);
    await api.signIn('login', {
      'email': 'person@example.org',
      'password': 'long-password',
    });
    server.answer = (_) => problem(401, 'Please sign in again.');
    final expired = expectLater(api.expired, emits(null));
    await expectLater(api.request('GET', 'links'), _fails(401));
    await expired;
    expect(tokens.token, isNull);
    expect(server.paths, ['login', 'links', 'refresh']);
  });

  test('without a network the saved session stays', () async {
    final tokens = MemoryTokens('refresh-1');
    final api = Api(
      _server,
      tokens,
      adapter: FakeServer(
        (request) => throw DioException.connectionError(
          requestOptions: request,
          reason: 'refused',
        ),
      ),
    );
    await expectLater(api.restore(), _fails(0));
    expect(tokens.token, 'refresh-1');
  });

  test(
    'an answer to an earlier session is not retried in the next one',
    () async {
      final gate = Completer<void>();
      final server = FakeServer((request) async {
        switch (request.path) {
          case 'login':
            return session('access-1', 'refresh-1');
          case 'logout':
            return ResponseBody.fromString('', 204);
          default:
            await gate.future;
            return problem(401, 'Please sign in again.');
        }
      });
      final api = Api(_server, MemoryTokens(), adapter: server);
      await api.signIn('login', {
        'email': 'person@example.org',
        'password': 'long-password',
      });
      final slow = expectLater(api.request('GET', 'links'), _fails(401));
      await api.signOut();
      await api.signIn('login', {
        'email': 'person@example.org',
        'password': 'long-password',
      });
      gate.complete();
      await slow;
      expect(server.paths, ['login', 'links', 'logout', 'login']);
    },
  );

  test('HTML from a proxy becomes a readable message', () async {
    ResponseBody html(int status) => ResponseBody.fromString(
      '<h1>Bad gateway</h1>',
      status,
      headers: {
        'content-type': ['text/html'],
      },
    );
    final server = FakeServer((_) => html(502));
    final api = Api(_server, MemoryTokens(), adapter: server);
    await expectLater(api.request('GET', 'links'), _fails(502));
    server.answer = (_) => html(200);
    await expectLater(api.request('GET', 'links'), _fails(0));
  });

  test(
    'changing the password tells the server which session to keep',
    () async {
      final tokens = MemoryTokens('refresh-1');
      final server = FakeServer((request) {
        if (request.path == 'refresh') {
          return tokens.token == 'refresh-1'
              ? session('access-1', 'refresh-2')
              : session('access-2', 'refresh-3');
        }
        return request.headers['Authorization'] == 'Bearer access-1'
            ? problem(401, 'Please sign in again.')
            : json(null, status: 204);
      });
      final api = Api(_server, tokens, adapter: server);
      await api.restore();
      // access-1 has expired by now, so the token to keep is a newer one.
      await AccountRepo(api).changePassword('old-password', 'new-password');
      expect(server.requests.last.path, 'account/password');
      expect(server.requests.last.headers['Cookie'], 'refresh=refresh-3');
      expect(server.requests.last.data, {
        'current': 'old-password',
        'password': 'new-password',
      });
      await api.request('GET', 'links');
      expect(server.requests.last.headers['Cookie'], isNull);
    },
  );
}
