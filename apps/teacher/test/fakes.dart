import 'package:cookie_jar/cookie_jar.dart';
import 'package:eduway_core/eduway_core.dart';
import 'package:eduway_teacher/main.dart';
import 'package:eduway_teacher/src/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const centre = Organization(id: 'o1', name: 'Bright Future', type: 'course_center', status: 'active');
const school = Organization(id: 'o2', name: 'Maktab 1', type: 'private_school', status: 'active');

/// A centre teacher's role, as the "Teacher" role is made for a new centre.
const teacherGrants = Grants(all: false, permissions: {'myLessons.view', 'myLessons.attendance'});

Account account({
  String role = 'teacher',
  bool mustChange = false,
  bool director = false,
  Organization org = centre,
  Grants grants = teacherGrants,
}) =>
    Account(
      id: 'u1',
      actorType: 'user',
      organizationId: org.id,
      fullName: 'Otabek Mirzayev',
      phone: '+998902100001',
      mustChangePassword: mustChange,
      role: role,
      isDirector: director,
      organization: org,
      grants: grants,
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

// ── A centre's lessons, as the API sends them ───────────────────────────────

const today = '2026-12-03';

Map<String, dynamic> lessonJson({
  required String date,
  String state = 'upcoming',
  String? originalDate,
  String sessionId = 's1',
  Map<String, int>? attendance,
}) =>
    {
      'sessionId': sessionId,
      'scheduleId': 'sch1',
      'originalDate': originalDate ?? date,
      'date': date,
      'color': 0,
      'startTime': '15:00',
      'endTime': '16:30',
      'roomName': '101-xona',
      'teacherName': 'Otabek Mirzayev',
      'state': state,
      'attendance': attendance == null ? null : {...attendance, 'total': attendance.values.fold(0, (a, b) => a + b)},
      'moved': originalDate != null,
      'reason': null,
    };

/// Three students in English B1; [marks] maps a student id to their status once taken.
Map<String, dynamic> detailJson({
  String date = today,
  String state = 'today',
  Map<String, (String, String?)> marks = const {},
  String billingType = 'daily',
}) =>
    {
      'today': today,
      'courseId': 'c1',
      'courseName': 'English B1',
      'lesson': lessonJson(date: date, state: state),
      'scheduleStatus': 'running',
      'students': [
        for (final (id, name) in const [('st1', 'Ali Valiyev'), ('st2', 'Laylo Karimova'), ('st3', 'Bobur Toshev')])
          {
            'studentId': id,
            'fullName': name,
            'status': marks[id]?.$1,
            'reason': marks[id]?.$2,
            'charged': marks[id]?.$1 == 'absent' ? true : (marks[id]?.$1 == 'excused' ? false : null),
          },
      ],
      'recordedAt': marks.isEmpty ? null : '2026-12-03T10:15:00.000Z',
      'recordedByName': marks.isEmpty ? null : 'Otabek Mirzayev',
      'billingType': billingType,
      'canCharge': false,
    };

/// Plays the API's lesson routes, remembering what was asked and saved.
class FakeLessons implements LessonsApi {
  FakeLessons({Map<String, dynamic>? home, this.groups = const []}) : homeJson = home;

  Map<String, dynamic>? homeJson;
  final List<Map<String, dynamic>> groups;
  final lessons = <LessonKey, Map<String, dynamic>>{};
  final calendars = <String, Map<String, dynamic>>{};
  final saves = <(LessonKey, List<AttendanceEntry>)>[];
  final calendarMonths = <String?>[];
  var homeCalls = 0;

  @override
  Future<MyLessons> myLessons() async {
    homeCalls++;
    return MyLessons.fromJson(homeJson ?? {'today': today, 'fullName': '', 'lessons': [], 'groups': groups});
  }

  @override
  Future<CalendarMonth> calendar(String courseId, {String? month}) async {
    calendarMonths.add(month);
    return CalendarMonth.fromJson(calendars[month ?? '2026-12']!);
  }

  @override
  Future<LessonDetail> lesson(LessonKey key) async => LessonDetail.fromJson(lessons[key]!);

  @override
  Future<LessonDetail> saveAttendance(LessonKey key, List<AttendanceEntry> entries) async {
    saves.add((key, entries));
    final saved = detailJson(
      date: key.originalDate,
      state: 'taken',
      marks: {for (final e in entries) e.studentId: (e.status.name, e.reason)},
    );
    lessons[key] = saved;
    return LessonDetail.fromJson(saved);
  }
}

Future<void> pumpApp(WidgetTester tester, FakeAuth auth, {FakeLessons? lessons}) async {
  await tester.pumpWidget(ProviderScope(
    overrides: [
      authApiProvider.overrideWithValue(auth),
      lessonsApiProvider.overrideWithValue(lessons ?? FakeLessons()),
      apiClientProvider.overrideWithValue(
        ApiClient(baseUrl: 'https://api.test/api', cookies: CookieJar(), language: () => 'en'),
      ),
    ],
    child: const TeacherApp(),
  ));
  await tester.pumpAndSettle();
}
