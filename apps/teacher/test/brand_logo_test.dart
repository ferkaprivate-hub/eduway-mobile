import 'package:cookie_jar/cookie_jar.dart';
import 'package:eduway_core/eduway_core.dart';
import 'package:eduway_teacher/main.dart';
import 'package:eduway_teacher/src/opening.dart';
import 'package:eduway_teacher/src/screens/not_teacher_screen.dart';
import 'package:eduway_teacher/src/screens/sign_in_screen.dart';
import 'package:eduway_teacher/src/state.dart';
import 'package:eduway_teacher/src/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

/// The asset the [BrandLogo] under [of] draws.
String logoAsset(WidgetTester tester, Finder of) {
  final image = tester.widget<Image>(find.descendant(of: of, matching: find.byType(Image)));
  return (image.image as AssetImage).assetName;
}

/// The app with the phone in [brightness], 750 ms into the opening (mid-shine).
Future<void> openingIn(WidgetTester tester, Brightness brightness) async {
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authApiProvider.overrideWithValue(FakeAuth()),
      lessonsApiProvider.overrideWithValue(FakeLessons()),
      apiClientProvider.overrideWithValue(
        ApiClient(baseUrl: 'https://api.test/api', cookies: CookieJar(), language: () => 'en'),
      ),
    ],
    child: const TeacherApp(),
  ));
  for (var ms = 0; ms < 750; ms += 16) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  testWidgets('a dark theme shows the bright-blue logo, a light one the navy logo', (tester) async {
    for (final (brightness, asset) in const [
      (Brightness.dark, 'assets/logo_dark.png'),
      (Brightness.light, 'assets/logo.png'),
      (Brightness.dark, 'assets/logo_dark.png'),
    ]) {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: const Center(child: BrandLogo(size: 40)),
      ));
      // Switching theme is animated: let it finish, as on a phone.
      await tester.pumpAndSettle();
      expect(logoAsset(tester, find.byType(BrandLogo)), asset, reason: '$brightness');
      expect(tester.getSize(find.byType(BrandLogo)), const Size(40, 40));
    }
  });

  testWidgets('phone in dark mode: the opening and sign-in show the bright-blue logo', (tester) async {
    await openingIn(tester, Brightness.dark);
    expect(logoAsset(tester, find.byKey(Opening.logoKey)), 'assets/logo_dark.png');

    await tester.pumpAndSettle();
    expect(find.byKey(Opening.logoKey), findsNothing);
    expect(logoAsset(tester, find.byType(SignInScreen)), 'assets/logo_dark.png');
  });

  testWidgets('phone in light mode: the opening and sign-in keep the navy logo', (tester) async {
    await openingIn(tester, Brightness.light);
    expect(logoAsset(tester, find.byKey(Opening.logoKey)), 'assets/logo.png');

    await tester.pumpAndSettle();
    expect(logoAsset(tester, find.byType(SignInScreen)), 'assets/logo.png');
  });

  testWidgets('phone in dark mode: not-teacher shows the bright-blue logo', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester, FakeAuth()..restored = account(role: 'admin', director: true));
    expect(logoAsset(tester, find.byType(NotTeacherScreen)), 'assets/logo_dark.png');
  });
}
