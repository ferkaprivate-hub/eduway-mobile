import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'src/screens/change_password_screen.dart';
import 'src/screens/home_screen.dart';
import 'src/screens/not_teacher_screen.dart';
import 'src/screens/sign_in_screen.dart';
import 'src/state.dart';
import 'src/widgets.dart';

void main() => runApp(const ProviderScope(child: TeacherApp()));

/// EduWay's blue, as on the website's buttons (Tailwind sky-600).
const brandBlue = Color(0xFF0284C7);

ThemeData _theme(Brightness brightness) => ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: brandBlue, brightness: brightness),
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
    );

class TeacherApp extends ConsumerWidget {
  const TeacherApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(languageProvider);
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      // Not the generated `AppLocalizations.localizationsDelegates`: Flutter's
      // generator still lists the Material texts of `flutter_localizations`,
      // which the widgets from `material_ui` no longer see, so every built-in
      // word (Paste, Back, the date picker) would be missing in Uzbek and Russian.
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: const AppGate(),
    );
  }
}

/// Which screen the person belongs on, from who is signed in.
class AppGate extends ConsumerWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session.isLoading) return const _Splash();
    if (session.hasError) return _Unreachable(error: session.error!);

    final account = session.value;
    if (account == null) return const SignInScreen();
    if (account.mustChangePassword) return const ChangePasswordScreen();
    if (!account.isTeacher) return const NotTeacherScreen();
    return HomeScreen(account: account);
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: BrandLogo(size: 96)));
}

/// The kept session could not be checked: no connection. Not signed out.
class _Unreachable extends ConsumerWidget {
  const _Unreachable({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, size: 48),
                const SizedBox(height: 16),
                Text(errorText(context, error), textAlign: TextAlign.center),
                const SizedBox(height: 24),
                FilledButton(onPressed: () => ref.read(sessionProvider.notifier).retry(), child: Text(t.tryAgain)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
