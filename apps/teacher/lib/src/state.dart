import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:eduway_core/eduway_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The languages the app (and the API) speak.
const languages = ['uz', 'ru', 'en'];

const _userAgent = 'EduWay Teacher/0.1.0';

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(
    baseUrl: EduwayEnvironment.current.apiBaseUrl,
    cookies: secureCookieJar(),
    language: () => ref.read(languageProvider),
    userAgent: _userAgent,
  );
  ref.onDispose(client.close);
  return client;
});

final authApiProvider = Provider<AuthApi>((ref) => AuthApi(ref.watch(apiClientProvider)));

/// Where this phone remembers things that are not the session.
final preferencesProvider = Provider<FlutterSecureStorage>((ref) => const FlutterSecureStorage());

/// The language on screen.
///
/// As on the website: the account's choice once someone is signed in, else
/// the one chosen on this phone, else the phone's own language when it is one
/// of ours, else Uzbek.
final languageProvider = NotifierProvider<LanguageController, String>(LanguageController.new);

class LanguageController extends Notifier<String> {
  static const _key = 'eduway.language';

  @override
  String build() {
    unawaited(_loadSaved());
    final device = PlatformDispatcher.instance.locale.languageCode;
    return languages.contains(device) ? device : 'uz';
  }

  Future<void> _loadSaved() async {
    try {
      final saved = await ref.read(preferencesProvider).read(key: _key);
      if (saved != null && languages.contains(saved)) state = saved;
    } catch (_) {
      // Nothing saved, or no storage (a test): the default stands.
    }
  }

  /// The person picked [language]: remembered here, and on the account when
  /// signed in, so the website and the other apps follow.
  Future<void> choose(String language) async {
    await adopt(language);
    if (ref.read(sessionProvider).value != null) {
      try {
        await ref.read(authApiProvider).setLanguage(language);
      } on ApiError {
        // Shown in this language here regardless; the account catches up next time.
      }
    }
  }

  /// Use [language] without telling the server: the account's own choice.
  Future<void> adopt(String language) async {
    if (!languages.contains(language)) return;
    state = language;
    try {
      await ref.read(preferencesProvider).write(key: _key, value: language);
    } catch (_) {}
  }
}

/// Who is signed in on this phone: null when nobody is.
///
/// Loading at start-up asks the server about the session kept from last time.
/// An error here means the server could not be asked (no connection), which is
/// not the same as being signed out. It is not retried behind a splash screen
/// (Riverpod's default): the person is told and given a "Try again".
final sessionProvider = AsyncNotifierProvider<SessionController, Account?>(
  SessionController.new,
  retry: (_, _) => null,
);

class SessionController extends AsyncNotifier<Account?> {
  /// The password typed at sign-in, kept in memory only while a new one is
  /// required, so the person is not asked to type it twice.
  String? givenPassword;

  @override
  Future<Account?> build() async {
    // The session can end under any screen (refused at refresh): back to sign-in.
    final ended = ref.read(apiClientProvider).sessionEnded.listen((_) {
      givenPassword = null;
      state = const AsyncData(null);
    });
    ref.onDispose(ended.cancel);

    final account = await ref.read(authApiProvider).restore();
    _adoptLanguage(account);
    return account;
  }

  /// Throws [ApiError] for the sign-in screen to show.
  Future<void> signIn(String phone, String password) async {
    final account = await ref.read(authApiProvider).signIn(phone, password);
    givenPassword = account.mustChangePassword ? password : null;
    _adoptLanguage(account);
    state = AsyncData(account);
  }

  /// The server ends every session when the password changes, so this signs
  /// straight back in with the new one.
  Future<void> changePassword({required String current, required String next}) async {
    final account = state.value;
    if (account == null) return;
    final auth = ref.read(authApiProvider);
    await auth.changePassword(current, next);
    givenPassword = null;
    state = AsyncData(await auth.signIn(account.phone, next));
  }

  Future<void> signOut() async {
    await ref.read(authApiProvider).signOut();
    givenPassword = null;
    state = const AsyncData(null);
  }

  /// Ask the server again, after it could not be reached.
  void retry() => ref.invalidateSelf();

  void _adoptLanguage(Account? account) {
    final language = account?.language;
    if (language != null) unawaited(ref.read(languageProvider.notifier).adopt(language));
  }
}

// ── A course centre teacher's lessons ───────────────────────────────────────

final lessonsApiProvider = Provider<LessonsApi>((ref) => LessonsApi(ref.watch(apiClientProvider)));

/// Today's lessons and the teacher's groups. Asked again whenever the home
/// screen is opened afresh, pulled down, or a register is saved.
///
/// A failure is shown with a "Try again" rather than retried behind a spinner
/// (Riverpod's default), so a teacher with no signal is told so.
final myLessonsProvider = FutureProvider.autoDispose<MyLessons>(
  (ref) => ref.watch(lessonsApiProvider).myLessons(),
  retry: (_, _) => null,
);

/// One group's month: `(courseId, month)`, the month null for the current one.
final calendarProvider = FutureProvider.autoDispose.family<CalendarMonth, (String, String?)>(
  (ref, args) => ref.watch(lessonsApiProvider).calendar(args.$1, month: args.$2),
  retry: (_, _) => null,
);

/// One lesson, open. Saving the register replaces it with the server's own
/// answer, and the day and calendars are asked again, so nothing on screen
/// needs a manual refresh.
final lessonProvider = AsyncNotifierProvider.autoDispose.family<LessonController, LessonDetail, LessonKey>(
  LessonController.new,
  retry: (_, _) => null,
);

class LessonController extends AsyncNotifier<LessonDetail> {
  LessonController(this.key);

  final LessonKey key;

  @override
  Future<LessonDetail> build() => ref.read(lessonsApiProvider).lesson(key);

  /// Throws [ApiError] for the screen to show; the register stays as typed.
  Future<void> save(List<AttendanceEntry> entries) async {
    final saved = await ref.read(lessonsApiProvider).saveAttendance(key, entries);
    state = AsyncData(saved);
    ref.invalidate(myLessonsProvider);
    ref.invalidate(calendarProvider);
  }
}
