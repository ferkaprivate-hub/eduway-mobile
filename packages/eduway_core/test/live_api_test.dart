// Runs against a real API, only when asked to:
//
//     EDUWAY_LIVE_API=http://localhost:3000/api flutter test test/live_api_test.dart
//
// Meant for the local API with its seed (`pnpm --filter @edu/api seed`), never
// test or production: it creates a teacher and their sign-in, and deletes the
// teacher afterwards.
@Tags(['live'])
library;

import 'dart:io' show Cookie, Platform;
import 'dart:math';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:eduway_core/eduway_core.dart';
import 'package:flutter_test/flutter_test.dart';

final base = Platform.environment['EDUWAY_LIVE_API'];

ApiClient client(CookieJar jar, [String language = 'en']) =>
    ApiClient(baseUrl: base!, cookies: jar, language: () => language, userAgent: 'EduWay core test');

void main() {
  final skip = base == null ? 'set EDUWAY_LIVE_API to run against a local API' : null;

  test('a teacher signs in from the app, end to end', () async {
    // The director makes the teacher and their sign-in, as on the website.
    final director = client(CookieJar());
    final directorAccount = await AuthApi(director).signIn('901000001', 'seed-password-123');
    expect(directorAccount.isDirector, isTrue);

    final phone = '9012${Random().nextInt(900000) + 100000}';
    final teacher = await director.post('/teachers', {'firstName': 'Ilova', 'lastName': 'Sinov', 'phone': phone}) as Map;
    final login = await director.post('/teachers/${teacher['id']}/account', {}) as Map;
    final tempPassword = login['tempPassword'] as String;

    try {
      // First sign-in: a one-time password, so a new one is required.
      final jar = CookieJar();
      final app = client(jar);
      final auth = AuthApi(app);
      var me = await auth.signIn(phone, tempPassword);
      expect(me.isTeacher, isTrue);
      expect(me.mustChangePassword, isTrue);
      expect(me.organization, isNotNull);

      // A write carries the CSRF token: without it this would be a 403.
      const newPassword = 'Ilova-sinov-2026!';
      await auth.changePassword(tempPassword, newPassword);
      expect(await auth.restore(), isNull, reason: 'changing the password ends every session');

      me = await auth.signIn(phone, newPassword);
      expect(me.mustChangePassword, isFalse);

      // After 15 minutes the access and CSRF cookies have both expired and only
      // the refresh cookie is left. The first request may well be a write: the
      // API checks the session before the CSRF token, so it answers 401, the
      // client renews, and the retry carries the new CSRF token.
      final kept = CookieJar();
      for (final c in await jar.loadForRequest(Uri.parse('$base/auth/refresh'))) {
        if (c.name != 'refresh_token') continue;
        await kept.saveFromResponse(Uri.parse('$base/auth/refresh'), [Cookie(c.name, c.value)..path = '/api/auth']);
      }
      final later = AuthApi(client(kept));
      expect((await later.setLanguage('uz')).language, 'uz', reason: 'a write after both short cookies expired');
      expect((await later.me()).id, me.id, reason: '/auth/me after the access cookie expired');

      // Errors come back in the language asked for.
      final ru = AuthApi(client(CookieJar(), 'ru'));
      final wrong = await ru.signIn(phone, 'not-the-password').then<ApiError?>((_) => null, onError: (Object e) => e as ApiError);
      expect(wrong!.isAuthError, isTrue);
      expect(RegExp('[а-яА-Я]').hasMatch(wrong.message), isTrue, reason: 'Russian: ${wrong.message}');

      // Signing out ends the session on the server too.
      await later.signOut();
      expect(await later.restore(), isNull);
    } finally {
      await director.delete('/teachers/${teacher['id']}');
    }
  }, skip: skip, timeout: const Timeout(Duration(minutes: 2)));
}
