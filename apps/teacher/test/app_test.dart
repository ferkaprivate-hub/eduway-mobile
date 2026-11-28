import 'package:cookie_jar/cookie_jar.dart';
import 'package:eduway_core/eduway_core.dart';
import 'package:eduway_teacher/main.dart';
import 'package:eduway_teacher/src/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const org = Organization(id: 'o1', name: 'Bright Future', type: 'course_center', status: 'active');

Account account({String role = 'teacher', bool mustChange = false, bool director = false}) => Account(
      id: 'u1',
      actorType: 'user',
      organizationId: 'o1',
      fullName: 'Otabek Mirzayev',
      phone: '+998902100001',
      mustChangePassword: mustChange,
      role: role,
      isDirector: director,
      organization: org,
    );

/// Plays the API's sign-in endpoints.
class FakeAuth implements AuthApi {
  Object? restored;
  Account Function(String phone, String password)? onSignIn;
  final changes = <(String, String)>[];
  final signIns = <(String, String)>[];

  @override
  Future<Account?> restore() async {
    final r = restored;
    if (r is Exception) throw r;
    return r as Account?;
  }

  @override
  Future<Account> signIn(String phone, String password) async {
    signIns.add((phone, password));
    return onSignIn!(phone, password);
  }

  @override
  Future<void> changePassword(String currentPassword, String newPassword) async => changes.add((currentPassword, newPassword));

  @override
  Future<void> signOut() async {}

  @override
  Future<Account> me() => throw UnimplementedError();

  @override
  Future<Account> setLanguage(String language) async => account();
}

Future<void> pumpApp(WidgetTester tester, FakeAuth auth) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authApiProvider.overrideWithValue(auth),
      apiClientProvider.overrideWithValue(
        ApiClient(baseUrl: 'https://api.test/api', cookies: CookieJar(), language: () => 'en'),
      ),
    ],
    child: const TeacherApp(),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('signed out: the sign-in form, its checks, and the server’s answer', (tester) async {
    final auth = FakeAuth()
      ..onSignIn = (_, _) => throw const ApiError(status: 401, code: 'UNAUTHENTICATED', message: 'Phone or password is incorrect.');
    await pumpApp(tester, auth);

    expect(find.text('Use the phone number and password your school or centre gave you.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Fill this in.'), findsNWidgets(2));

    await tester.enterText(find.byType(TextFormField).at(0), '90 210 00 01');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Phone or password is incorrect.'), findsOneWidget);
    expect(auth.signIns.single, ('90 210 00 01', 'wrong'));
  });

  testWidgets('a first sign-in asks for a new password, then opens the app', (tester) async {
    final auth = FakeAuth()..onSignIn = (_, p) => account(mustChange: p == 'given-123');
    await pumpApp(tester, auth);

    await tester.enterText(find.byType(TextFormField).at(0), '902100001');
    await tester.enterText(find.byType(TextFormField).at(1), 'given-123');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Choose your own password'), findsOneWidget);
    // The password typed a moment ago is not asked for again.
    expect(find.text('Password you were given'), findsNothing);

    await tester.enterText(find.byType(TextFormField).at(0), 'short');
    await tester.enterText(find.byType(TextFormField).at(1), 'different');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.text('At least 10 characters.'), findsOneWidget);
    expect(find.text('The passwords do not match.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'my-own-pass-1');
    await tester.enterText(find.byType(TextFormField).at(1), 'my-own-pass-1');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(auth.changes.single, ('given-123', 'my-own-pass-1'));
    expect(auth.signIns.last, ('+998902100001', 'my-own-pass-1'), reason: 'the API ended the session, so it signs back in');
    expect(find.text('Hello, Otabek Mirzayev'), findsOneWidget);
    expect(find.text('Course centre'), findsOneWidget);
  });

  testWidgets('a kept session that still needs a new password asks for the given one', (tester) async {
    await pumpApp(tester, FakeAuth()..restored = account(mustChange: true));
    expect(find.text('Choose your own password'), findsOneWidget);
    expect(find.text('Password you were given'), findsOneWidget);
  });

  testWidgets('a director’s sign-in is told this app is for teachers', (tester) async {
    await pumpApp(tester, FakeAuth()..restored = account(role: 'admin', director: true));
    expect(find.text('This app is for teachers'), findsOneWidget);
  });

  testWidgets('no connection at start-up is not a sign-out', (tester) async {
    await pumpApp(tester, FakeAuth()..restored = const ApiError.network('offline'));
    expect(find.text('Could not reach the server. Check your internet connection and try again.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
  });

  testWidgets('the language menu switches the whole app', (tester) async {
    await pumpApp(tester, FakeAuth());
    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('O‘zbekcha'));
    await tester.pumpAndSettle();
    expect(find.text('Maktabingiz yoki markazingiz bergan telefon raqam va parol bilan kiring.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Войти'), findsOneWidget);
  });
}
