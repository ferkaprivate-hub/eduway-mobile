import 'dart:async';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

import 'api_error.dart';

/// The one way an EduWay app talks to the API.
///
/// It signs in the way the website does, so the API needed no change for it:
/// the session is three cookies the server sets, kept in [cookies] (the phone's
/// secure storage in an app, memory in a test). No token is ever handled by
/// app code.
///
/// - `access_token` (path `/api`, 15 minutes) goes with every request.
/// - `refresh_token` (path `/api/auth`, 30 days) only with refresh and logout.
/// - `csrf_token` (path `/`) is echoed back as `X-CSRF-Token` on everything
///   that changes something: the API's double-submit check refuses a write
///   without it.
///
/// When the access token has expired, the first 401 starts one refresh and
/// every request that 401s meanwhile waits for that same one, then retries.
/// That is required, not an optimisation: each refresh rotates the token, so
/// a second refresh with the old one looks exactly like a stolen token being
/// replayed, and the API ends the whole session. The website does the same
/// (`apps/web/src/api/http.ts`).
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.cookies,
    required this._language,
    String? userAgent,
    HttpClientAdapter? adapter,
  })  : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 30),
            // Every status comes back as a response; this class decides what
            // is an error, so a 401 can be refreshed rather than thrown.
            validateStatus: (_) => true,
            headers: {'User-Agent': ?userAgent},
          ),
        ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
    _dio.interceptors.add(CookieManager(cookies));
  }

  final CookieJar cookies;

  /// The language on screen, asked on every request: the API answers its
  /// errors in it, and the person may switch while signed in.
  final String Function() _language;
  final Dio _dio;

  Future<_Refresh>? _refreshing;
  final _sessionEnded = StreamController<void>.broadcast();

  /// Fires when the session could not be kept alive (the refresh token was
  /// refused or has expired): the app should show sign-in.
  Stream<void> get sessionEnded => _sessionEnded.stream;

  String get baseUrl => _dio.options.baseUrl;

  /// These answer for the session itself, so a 401 from them is the answer,
  /// not a reason to refresh and try again.
  static const _noRefresh = {'/auth/login', '/auth/refresh', '/auth/logout', '/auth/setup'};

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) => _send('GET', path, query: query);

  Future<dynamic> post(String path, [Object? body]) => _send('POST', path, body: body);

  Future<dynamic> patch(String path, [Object? body]) => _send('PATCH', path, body: body);

  Future<dynamic> put(String path, [Object? body]) => _send('PUT', path, body: body);

  Future<dynamic> delete(String path, [Object? body]) => _send('DELETE', path, body: body);

  /// Forgets the session on this phone (signing out does this after telling
  /// the server).
  Future<void> clearSession() => cookies.deleteAll();

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool retried = false,
  }) async {
    final Response<dynamic> res;
    try {
      res = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method, headers: await _headers(method, path)),
      );
    } on DioException catch (e) {
      throw ApiError.network(e.message ?? e.type.name);
    }

    final status = res.statusCode ?? 0;
    if (status == 401 && !retried && !_noRefresh.contains(path)) {
      switch (await _refresh()) {
        case _Refresh.renewed:
          return _send(method, path, body: body, query: query, retried: true);
        case _Refresh.refused:
          _sessionEnded.add(null);
        case _Refresh.unreachable:
          // No answer is not a "no": the session may well be fine, so the
          // person is not signed out for a dropped connection.
          throw const ApiError.network('refresh unreachable');
      }
    }
    if (status >= 400) throw ApiError.fromBody(status, res.data);
    if (status == 204) return null;
    return res.data;
  }

  Future<Map<String, String>> _headers(String method, String path) async {
    final headers = <String, String>{
      // The API answers its errors in this language.
      'Accept-Language': _language(),
    };
    if (method != 'GET' && method != 'HEAD') {
      final csrf = await _csrfToken(path);
      if (csrf != null) headers['X-CSRF-Token'] = csrf;
    }
    return headers;
  }

  Future<String?> _csrfToken(String path) async {
    final sent = await cookies.loadForRequest(Uri.parse('$baseUrl$path'));
    for (final c in sent) {
      if (c.name == 'csrf_token') return Uri.decodeComponent(c.value);
    }
    return null;
  }

  /// One refresh, shared by every request that is waiting for it.
  Future<_Refresh> _refresh() {
    return _refreshing ??= () async {
      try {
        final res = await _dio.post<dynamic>(
          '/auth/refresh',
          options: Options(headers: {'Accept-Language': _language()}),
        );
        return switch (res.statusCode) {
          200 => _Refresh.renewed,
          401 || 403 => _Refresh.refused,
          _ => _Refresh.unreachable,
        };
      } on DioException {
        return _Refresh.unreachable;
      }
    }()
        .whenComplete(() {
      // Cleared a moment later, so every caller already waiting sees this
      // result before a new 401 can start the next refresh.
      scheduleMicrotask(() => _refreshing = null);
    });
  }

  void close() {
    _sessionEnded.close();
    _dio.close();
  }
}

/// How a refresh went: a new session, a definite no, or no answer at all.
enum _Refresh { renewed, refused, unreachable }
