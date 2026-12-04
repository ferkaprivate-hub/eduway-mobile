import 'dart:async';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:eduway_core/eduway_core.dart';
import 'package:eduway_teacher/main.dart';
import 'package:eduway_teacher/src/opening.dart';
import 'package:eduway_teacher/src/screens/home_screen.dart';
import 'package:eduway_teacher/src/screens/sign_in_screen.dart';
import 'package:eduway_teacher/src/state.dart';
import 'package:eduway_teacher/src/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

/// A session check that answers only when told to.
class SlowAuth extends FakeAuth {
  final answer = Completer<void>();

  @override
  Future<Account?> restore() async {
    await answer.future;
    return super.restore();
  }
}

/// The app's first frame, without waiting for anything.
Future<void> start(WidgetTester tester, FakeAuth auth, {FakeLessons? lessons}) => tester.pumpWidget(ProviderScope(
      overrides: [
        authApiProvider.overrideWithValue(auth),
        lessonsApiProvider.overrideWithValue(lessons ?? FakeLessons()),
        apiClientProvider.overrideWithValue(
          ApiClient(baseUrl: 'https://api.test/api', cookies: CookieJar(), language: () => 'en'),
        ),
      ],
      child: const TeacherApp(),
    ));

/// Frame by frame, as a phone would draw it.
Future<void> play(WidgetTester tester, int ms) async {
  for (var left = ms; left > 0; left -= 16) {
    await tester.pump(Duration(milliseconds: left < 16 ? left : 16));
  }
}

final openingLogo = find.byKey(Opening.logoKey);
final signInLogo = find.descendant(of: find.byType(SignInScreen), matching: find.byType(BrandLogo));

/// The opacity nearest above [finder].
double opacityOf(WidgetTester tester, Finder finder) =>
    tester.widget<Opacity>(find.ancestor(of: finder, matching: find.byType(Opacity)).first).opacity;

double shineOf(WidgetTester tester) => tester.widget<LogoShine>(find.byType(LogoShine)).progress;

/// Where the opening's logo sits once it has risen: 96 × 96 in the middle.
Rect centred(WidgetTester tester) => Rect.fromCenter(center: tester.getCenter(find.byType(Opening)), width: 96, height: 96);

void main() {
  testWidgets('the logo rises, shines, then lands on sign-in’s own logo', (tester) async {
    await start(tester, FakeAuth());
    // The first frame is the launch screen: the background, no logo yet.
    expect(opacityOf(tester, openingLogo), 0);

    await play(tester, 250);
    expect(opacityOf(tester, openingLogo), inExclusiveRange(0, 1));
    final rising = tester.getRect(openingLogo);
    expect(rising.width, lessThan(96), reason: 'scaled from 0.94');
    expect(rising.center.dy, greaterThan(centred(tester).center.dy), reason: 'rising from below');
    expect(shineOf(tester), 0);
    // Sign-in is known already, but stays out of sight while the logo opens.
    expect(opacityOf(tester, find.byType(SignInScreen)), 0);

    await play(tester, 550); // 800 ms: risen, the light half-way across
    expect(opacityOf(tester, openingLogo), 1);
    expect(tester.getRect(openingLogo), rectMoreOrLessEquals(centred(tester)));
    expect(shineOf(tester), inExclusiveRange(0, 1));

    await play(tester, 550); // 1350 ms: gliding
    final gliding = tester.getRect(openingLogo);
    expect(shineOf(tester), 1);
    expect(opacityOf(tester, signInLogo), 0, reason: 'sign-in’s own logo waits for the opening’s');
    expect(opacityOf(tester, find.byType(SignInScreen)), inExclusiveRange(0, 1));

    await play(tester, 200); // 1550 ms: all but landed
    final lastFlight = tester.getRect(openingLogo);

    await play(tester, 100);
    expect(openingLogo, findsNothing);
    expect(opacityOf(tester, signInLogo), 1);
    expect(opacityOf(tester, find.byType(SignInScreen)), 1);
    expect(tester.hasRunningAnimations, isFalse);

    // Sign-in's logo, now still, is where the glide was heading.
    final landing = tester.getRect(signInLogo);
    expect(landing.size, const Size(72, 72));
    expect(gliding.width, inExclusiveRange(72, 96));
    expect(gliding.center.dy, inExclusiveRange(landing.center.dy, centred(tester).center.dy));
    expect(lastFlight, rectMoreOrLessEquals(landing, epsilon: .25), reason: 'no jump at the end');
    expect(find.text('Use the phone number and password your school or centre gave you.'), findsOneWidget);
  });

  testWidgets('a slow session check holds the finished logo, then hands over', (tester) async {
    final auth = SlowAuth();
    await start(tester, auth);

    await play(tester, 1500);
    expect(opacityOf(tester, openingLogo), 1);
    expect(tester.getRect(openingLogo), rectMoreOrLessEquals(centred(tester)));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(SignInScreen), findsNothing);

    await play(tester, 700); // past 2 s: a small spinner under the logo
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.getCenter(find.byType(CircularProgressIndicator)).dy, greaterThan(centred(tester).bottom));
    expect(tester.getRect(openingLogo), rectMoreOrLessEquals(centred(tester)));

    auth.answer.complete();
    await play(tester, 250);
    expect(tester.getRect(openingLogo).center.dy, lessThan(centred(tester).center.dy), reason: 'gliding to sign-in');

    await tester.pumpAndSettle();
    expect(openingLogo, findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(opacityOf(tester, signInLogo), 1);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });

  testWidgets('with reduce motion it only fades', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await start(tester, FakeAuth());

    Rect? landing;
    for (var ms = 0; ms < 200; ms += 16) {
      await tester.pump(const Duration(milliseconds: 16));
      if (openingLogo.evaluate().isEmpty) break;
      expect(tester.getRect(openingLogo), centred(tester), reason: 'no rise, no glide');
      expect(shineOf(tester), 0, reason: 'no shine');
      landing ??= tester.getRect(signInLogo);
      expect(tester.getRect(signInLogo), landing, reason: 'sign-in does not slide');
      expect(opacityOf(tester, signInLogo), 1, reason: 'its own logo fades in with it');
    }
    expect(opacityOf(tester, find.byType(SignInScreen)), inExclusiveRange(0, 1));

    await play(tester, 100);
    expect(openingLogo, findsNothing);
    expect(opacityOf(tester, find.byType(SignInScreen)), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('signed in: the logo fades out as home fades in, once', (tester) async {
    await start(tester, FakeAuth()..restored = account());

    await play(tester, 1350);
    final leaving = tester.getRect(openingLogo);
    expect(leaving.center, offsetMoreOrLessEquals(centred(tester).center), reason: 'no glide: home has no logo of its own');
    expect(leaving.width, greaterThan(96), reason: 'grows a little as it goes');
    expect(opacityOf(tester, openingLogo), inExclusiveRange(0, 1));
    expect(opacityOf(tester, find.byType(HomeScreen)), inExclusiveRange(0, 1));

    await tester.pumpAndSettle();
    expect(openingLogo, findsNothing);
    expect(find.text('Hello, Otabek Mirzayev'), findsOneWidget);

    // Signing out shows sign-in straight away: the opening is not played again.
    await tester.tap(find.byTooltip('Sign out'));
    await tester.pump();
    expect(openingLogo, findsNothing);
    expect(opacityOf(tester, signInLogo), 1);
    expect(opacityOf(tester, find.byType(SignInScreen)), 1);
  });

  testWidgets('no connection: the screen saying so fades in after the logo', (tester) async {
    await start(tester, FakeAuth()..restored = const ApiError.network('offline'));

    await play(tester, 1350);
    expect(tester.getRect(openingLogo).center, offsetMoreOrLessEquals(centred(tester).center));
    expect(opacityOf(tester, find.byType(Scaffold)), inExclusiveRange(0, 1));

    await tester.pumpAndSettle();
    expect(openingLogo, findsNothing);
    expect(find.text('Could not reach the server. Check your internet connection and try again.'), findsOneWidget);
  });
}
