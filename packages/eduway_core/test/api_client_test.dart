import 'dart:async';
import 'dart:convert';
import 'dart:io' show Cookie, SocketException;
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:eduway_core/eduway_core.dart';
import 'package:flutter_test/flutter_test.dart';

const base = 'https://api.test/api';

/// A stand-in for the network: [handle] plays the API.
class FakeApi implements HttpClientAdapter {
  FakeApi(this.handle);

  final FutureOr<ResponseBody> Function(RequestOptions request) handle;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return handle(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody json(int status, Object? body, {List<String> setCookie = const []}) => ResponseBody.fromString(
      body == null ? '' : jsonEncode(body),
      status,
      headers: {
        'content-type': ['application/json'],
        if (setCookie.isNotEmpty) 'set-cookie': setCookie,
      },
    );

String? cookieHeader(RequestOptions r) => r.headers['cookie'] as String?;

ApiClient clientFor(FakeApi api, CookieJar jar, {String language = 'uz'}) =>
    ApiClient(baseUrl: base, cookies: jar, language: () => language, adapter: api);

void main() {
  test('sends the language always, and the CSRF token only with writes', () async {
    final jar = CookieJar();
    await jar.saveFromResponse(Uri.parse('$base/auth/login'), [Cookie('csrf_token', 'abc123')..path = '/']);
    final api = FakeApi((_) => json(200, {'ok': true}));
    final client = clientFor(api, jar, language: 'ru');

    await client.get('/auth/me');
    await client.post('/tasks', {'title': 'x'});

    expect(api.requests[0].headers['Accept-Language'], 'ru');
    expect(api.requests[0].headers.containsKey('X-CSRF-Token'), isFalse);
    expect(api.requests[1].headers['X-CSRF-Token'], 'abc123');
    expect(api.requests[1].uri.toString(), '$base/tasks');
  });

  test('requests that 401 together share one refresh, then all succeed', () async {
    final jar = CookieJar();
    var refreshes = 0;
    final api = FakeApi((r) async {
      if (r.path == '/auth/refresh') {
        refreshes++;
        await Future<void>.delayed(const Duration(milliseconds: 50));
        return json(200, {'user': {}}, setCookie: ['access_token=fresh; Path=/api; HttpOnly']);
      }
      final fresh = cookieHeader(r)?.contains('access_token=fresh') ?? false;
      return fresh ? json(200, {'path': r.path}) : json(401, {'error': {'code': 'UNAUTHENTICATED', 'message': 'no'}});
    });
    final client = clientFor(api, jar);

    final answers = await Future.wait([client.get('/a'), client.get('/b'), client.get('/c')]);

    expect(refreshes, 1, reason: 'a second refresh with the rotated token would end the session');
    expect(answers.map((a) => (a as Map)['path']), ['/a', '/b', '/c']);
  });

  test('a refused refresh ends the session', () async {
    final api = FakeApi((r) => r.path == '/auth/refresh'
        ? json(401, {'error': {'code': 'UNAUTHENTICATED', 'message': 'expired'}})
        : json(401, {'error': {'code': 'UNAUTHENTICATED', 'message': 'Kirish kerak'}}));
    final client = clientFor(api, CookieJar());
    var ended = 0;
    client.sessionEnded.listen((_) => ended++);

    await expectLater(
      client.get('/auth/me'),
      throwsA(isA<ApiError>().having((e) => e.isAuthError, 'isAuthError', true).having((e) => e.message, 'message', 'Kirish kerak')),
    );
    await Future<void>.delayed(Duration.zero);
    expect(ended, 1);
  });

  test('no answer from the refresh is a network error, not a sign-out', () async {
    final api = FakeApi((r) => r.path == '/auth/refresh'
        ? throw const SocketException('offline')
        : json(401, {'error': {'code': 'UNAUTHENTICATED', 'message': 'no'}}));
    final client = clientFor(api, CookieJar());
    var ended = 0;
    client.sessionEnded.listen((_) => ended++);

    await expectLater(client.get('/auth/me'), throwsA(isA<ApiError>().having((e) => e.isNetwork, 'isNetwork', true)));
    await Future<void>.delayed(Duration.zero);
    expect(ended, 0);
  });

  test('a wrong password is answered, never refreshed', () async {
    var refreshes = 0;
    final api = FakeApi((r) {
      if (r.path == '/auth/refresh') refreshes++;
      return json(401, {'error': {'code': 'UNAUTHENTICATED', 'message': 'Telefon yoki parol noto‘g‘ri'}});
    });

    await expectLater(clientFor(api, CookieJar()).post('/auth/login', {'phone': '1', 'password': '2'}), throwsA(isA<ApiError>()));
    expect(refreshes, 0);
  });

  test("reads the API's error body: code, sentence, details, request id", () async {
    final api = FakeApi((_) => json(400, {
          'error': {
            'code': 'VALIDATION_FAILED',
            'message': 'Kiritilgan maʼlumotlarning baʼzilari noto‘g‘ri.',
            'details': [
              {'field': 'newPassword', 'message': 'Kamida 10 ta belgi'},
            ],
            'requestId': 'req-1',
          },
        }));

    final error = await clientFor(api, CookieJar()).post('/auth/me/password', {}).then<ApiError?>((_) => null, onError: (Object e) => e as ApiError);

    expect(error!.status, 400);
    expect(error.code, 'VALIDATION_FAILED');
    expect(error.details, ['Kamida 10 ta belgi']);
    expect(error.requestId, 'req-1');
  });

  test('a body that is not the API’s still gives a code by status', () async {
    final api = FakeApi((_) => ResponseBody.fromString('<html>Bad gateway</html>', 502, headers: {'content-type': ['text/html']}));
    final error = await clientFor(api, CookieJar()).get('/x').then<ApiError?>((_) => null, onError: (Object e) => e as ApiError);
    expect(error!.code, 'UPSTREAM_UNAVAILABLE');
  });

  test('the account is read from /auth/me', () {
    final account = Account.fromJson({
      'id': 'u1',
      'actorType': 'user',
      'organizationId': 'o1',
      'fullName': 'Otabek Mirzayev',
      'phone': '+998902100001',
      'mustChangePassword': true,
      'role': 'teacher',
      'isDirector': false,
      'language': null,
      'theme': null,
      'organization': {'id': 'o1', 'name': 'Maktab 5', 'type': 'private_school', 'status': 'active'},
    });
    expect(account.isTeacher, isTrue);
    expect(account.mustChangePassword, isTrue);
    expect(account.organization!.isSchool, isTrue);
  });
}
