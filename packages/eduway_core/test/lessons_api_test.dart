import 'dart:async';
import 'dart:convert';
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

ResponseBody json(int status, Object? body) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        'content-type': ['application/json'],
      },
    );

LessonsApi lessonsFor(FakeApi api) =>
    LessonsApi(ApiClient(baseUrl: base, cookies: CookieJar(), language: () => 'uz', adapter: api));

Map<String, dynamic> calendarLesson({String state = 'taken', String date = '2026-12-01', String? original}) => {
      'sessionId': 's1',
      'scheduleId': 'sch1',
      'originalDate': original ?? date,
      'date': date,
      'color': 3,
      'startTime': '15:00',
      'endTime': '16:30',
      'roomId': 'r1',
      'roomName': '101-xona',
      'teacherId': 't1',
      'teacherName': 'Aziza Karimova',
      'state': state,
      'attendance': state == 'taken' ? {'present': 8, 'late': 1, 'absent': 1, 'excused': 0, 'total': 10} : null,
      'moved': original != null,
      'reason': original != null ? 'Holiday' : null,
    };

Map<String, dynamic> lessonDetail({String state = 'today', String? recordedAt}) => {
      'today': '2026-12-03',
      'courseId': 'c1',
      'courseName': 'English B1',
      'lesson': calendarLesson(state: state, date: '2026-12-03'),
      'scheduleStatus': 'running',
      'students': [
        {'studentId': 'st1', 'fullName': 'Ali Valiyev', 'status': null, 'reason': null, 'charged': null},
        {'studentId': 'st2', 'fullName': 'Laylo Karimova', 'status': 'absent', 'reason': 'Ill', 'charged': true},
      ],
      'recordedAt': recordedAt,
      'recordedByName': recordedAt == null ? null : 'Aziza Karimova',
      'billingType': 'daily',
      'canCharge': false,
    };

void main() {
  test('my lessons: today, and the groups the teacher teaches', () async {
    final api = FakeApi((_) => json(200, {
          'today': '2026-12-03',
          'fullName': 'Aziza Karimova',
          'lessons': [
            {...calendarLesson(state: 'today', date: '2026-12-03'), 'courseId': 'c1', 'courseName': 'English B1'},
          ],
          'groups': [
            {'id': 'c1', 'name': 'English B1', 'studentCount': 10},
          ],
        }));

    final home = await lessonsFor(api).myLessons();

    expect(api.requests.single.uri.toString(), '$base/my-lessons');
    expect(home.today, '2026-12-03');
    expect(home.lessons.single.courseName, 'English B1');
    expect(home.lessons.single.state, LessonState.today);
    expect(home.lessons.single.key, const LessonKey(courseId: 'c1', sessionId: 's1', originalDate: '2026-12-03'));
    expect(home.groups.single.studentCount, 10);
  });

  test('a group’s month: lessons, moved ones, and the summary', () async {
    final api = FakeApi((_) => json(200, {
          'month': '2026-12',
          'today': '2026-12-03',
          'firstMonth': '2026-09',
          'lastMonth': '2026-12',
          'lessons': [
            calendarLesson(),
            calendarLesson(state: 'upcoming', date: '2026-12-10', original: '2026-12-08'),
          ],
          'movedAway': [
            {'sessionId': 's1', 'scheduleId': 'sch1', 'originalDate': '2026-12-08', 'movedTo': '2026-12-10', 'color': 3},
          ],
          'summary': {'lessons': 12, 'held': 1, 'notTaken': 0, 'attendancePercent': 90},
        }));

    final month = await lessonsFor(api).calendar('c1', month: '2026-12');

    expect(api.requests.single.uri.toString(), '$base/courses/c1/calendar?month=2026-12');
    expect(month.lessons.first.attendance!.came, 9);
    expect(month.lessons.first.attendance!.everyoneCame, isFalse);
    expect(month.lessons.last.movedToAnotherDay, isTrue);
    expect(month.movedAway.single.movedTo, '2026-12-10');
    expect((month.lessonCount, month.heldCount, month.attendancePercent), (12, 1, 90));
    expect(month.canGoBack, isTrue);
    expect(month.canGoOn, isFalse, reason: 'December is the last month with lessons');
  });

  test('the current month is asked for without a month', () async {
    final api = FakeApi((_) => json(200, {
          'month': '2026-12',
          'today': '2026-12-03',
          'firstMonth': null,
          'lastMonth': null,
          'lessons': [],
          'movedAway': [],
          'summary': {'lessons': 0, 'held': 0, 'notTaken': 0, 'attendancePercent': null},
        }));

    final month = await lessonsFor(api).calendar('c1');

    expect(api.requests.single.uri.toString(), '$base/courses/c1/calendar');
    expect(month.hasSchedule, isFalse);
    expect(month.attendancePercent, isNull);
  });

  test('a lesson opens by its slot and planned date', () async {
    final api = FakeApi((_) => json(200, lessonDetail()));
    const key = LessonKey(courseId: 'c1', sessionId: 's1', originalDate: '2026-12-03');

    final lesson = await lessonsFor(api).lesson(key);

    expect(api.requests.single.uri.toString(), '$base/courses/c1/lessons/s1/2026-12-03');
    expect(lesson.key, key);
    expect(lesson.students.first.status, isNull);
    expect(lesson.students.last.status, AttendanceStatus.absent);
    expect(lesson.students.last.charged, isTrue);
    expect(lesson.billedByLesson, isTrue);
    expect(lesson.canCharge, isFalse);
  });

  test('saving the register sends every line and answers with the lesson as saved', () async {
    final api = FakeApi((_) => json(200, {
          'lesson': lessonDetail(state: 'taken', recordedAt: '2026-12-03T10:15:00.000Z'),
          'changes': [],
        }));
    const key = LessonKey(courseId: 'c1', sessionId: 's1', originalDate: '2026-12-03');

    final saved = await lessonsFor(api).saveAttendance(key, const [
      AttendanceEntry(studentId: 'st1', status: AttendanceStatus.present, reason: '  '),
      AttendanceEntry(studentId: 'st2', status: AttendanceStatus.excused, reason: ' Family '),
    ]);

    final request = api.requests.single;
    expect(request.method, 'PUT');
    expect(request.uri.toString(), '$base/courses/c1/lessons/s1/2026-12-03/attendance');
    expect(request.data, {
      'entries': [
        {'studentId': 'st1', 'status': 'present', 'reason': null},
        {'studentId': 'st2', 'status': 'excused', 'reason': 'Family'},
      ],
    }, reason: 'a teacher never sends `charged`: the default stands');
    expect(saved.isTaken, isTrue);
    expect(saved.recordedAt, DateTime.utc(2026, 12, 3, 10, 15));
  });

  test('an account carries its role’s permissions', () {
    final teacher = Account.fromJson({
      'id': 'u1',
      'actorType': 'user',
      'role': 'teacher',
      'grants': {'all': false, 'permissions': ['myLessons.view', 'myLessons.attendance']},
    });
    final director = Account.fromJson({'id': 'u2', 'actorType': 'user', 'grants': {'all': true, 'permissions': []}});
    final old = Account.fromJson({'id': 'u3', 'actorType': 'user'});

    expect(teacher.can(['myLessons.attendance', 'groups.attendance']), isTrue);
    expect(teacher.can(['groups.schedules']), isFalse);
    expect(director.can(['anything.at.all']), isTrue);
    expect(old.can(['myLessons.view']), isFalse, reason: 'no grants is nothing, never everything');
  });
}
