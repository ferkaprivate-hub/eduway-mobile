import 'package:eduway_core/eduway_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

const englishKey = LessonKey(courseId: 'c1', sessionId: 's1', originalDate: today);

/// A centre teacher with one lesson today in English B1, and two groups.
FakeLessons centreDay({String state = 'today'}) => FakeLessons(
      home: {
        'today': today,
        'fullName': 'Otabek Mirzayev',
        'lessons': [
          {...lessonJson(date: today, state: state), 'courseId': 'c1', 'courseName': 'English B1'},
        ],
        'groups': [
          {'id': 'c1', 'name': 'English B1', 'studentCount': 3},
          {'id': 'c2', 'name': 'Math A', 'studentCount': 1},
        ],
      },
    )..lessons[englishKey] = detailJson();

/// December: Tuesdays and Thursdays, one taken with someone missing, one not
/// taken, today, and a Tuesday lesson moved to Thursday the 10th.
Map<String, dynamic> december() => {
      'month': '2026-12',
      'today': today,
      'firstMonth': '2026-09',
      'lastMonth': '2027-05',
      'lessons': [
        lessonJson(date: '2026-12-01', state: 'taken', attendance: {'present': 8, 'late': 1, 'absent': 1, 'excused': 0}),
        lessonJson(date: today, state: 'today'),
        lessonJson(date: '2026-12-10', originalDate: '2026-12-08', state: 'upcoming'),
      ],
      'movedAway': [
        {'sessionId': 's1', 'scheduleId': 'sch1', 'originalDate': '2026-12-08', 'movedTo': '2026-12-10', 'color': 0},
      ],
      'summary': {'lessons': 9, 'held': 1, 'notTaken': 0, 'attendancePercent': 90},
    };

Map<String, dynamic> november() => {
      'month': '2026-11',
      'today': today,
      'firstMonth': '2026-09',
      'lastMonth': '2027-05',
      'lessons': [lessonJson(date: '2026-11-03', state: 'notTaken')],
      'movedAway': [],
      'summary': {'lessons': 9, 'held': 9, 'notTaken': 1, 'attendancePercent': null},
    };

void main() {
  testWidgets('a centre teacher’s day: today’s lesson and their groups', (tester) async {
    await pumpApp(tester, FakeAuth()..restored = account(), lessons: centreDay());

    expect(find.text('Today, December 3'), findsOneWidget);
    expect(find.text('English B1'), findsNWidgets(2), reason: 'today’s lesson, and the group');
    expect(find.text('15:00–16:30 · 101-xona'), findsOneWidget);
    expect(find.text('Not taken'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Take attendance'), findsOneWidget);
    expect(find.text('My groups'), findsOneWidget);
    expect(find.text('3 students'), findsOneWidget);
    expect(find.text('1 student'), findsOneWidget);
  });

  testWidgets('a teacher with no groups is told they will appear', (tester) async {
    await pumpApp(tester, FakeAuth()..restored = account());
    expect(find.text('No groups yet'), findsOneWidget);
    expect(find.text('Take attendance'), findsNothing);
  });

  testWidgets('a school teacher keeps the placeholder until the school screens come', (tester) async {
    final lessons = FakeLessons();
    await pumpApp(tester, FakeAuth()..restored = account(org: school), lessons: lessons);
    expect(find.text('Your lessons will appear here.'), findsOneWidget);
    expect(lessons.homeCalls, 0, reason: 'My lessons is a course centre’s; the API refuses a school');
  });

  testWidgets('taking attendance: a mark, a reason, saved, and the summary', (tester) async {
    final lessons = centreDay();
    await pumpApp(tester, FakeAuth()..restored = account(), lessons: lessons);

    await tester.tap(find.text('Take attendance'));
    await tester.pumpAndSettle();

    expect(find.text('Thursday, December 3'), findsOneWidget);
    expect(find.text('3 present', findRichText: true), findsOneWidget, reason: 'everyone starts as present');
    expect(find.text('Ali Valiyev'), findsOneWidget);

    // Laylo, the second student, did not come.
    await tester.tap(find.text('A').at(1));
    await tester.pumpAndSettle();
    expect(find.text('Absent'), findsOneWidget);
    expect(find.text('Paid'), findsOneWidget, reason: 'a group billed by lessons: Absent is still paid for');
    await tester.enterText(find.byType(TextFormField), 'Ill');
    await tester.tap(find.text('Save attendance'));
    await tester.pumpAndSettle();

    final (key, entries) = lessons.saves.single;
    expect(key, englishKey);
    expect([for (final e in entries) (e.studentId, e.status, e.reason, e.charged)], [
      ('st1', AttendanceStatus.present, null, null),
      ('st2', AttendanceStatus.absent, 'Ill', null),
      ('st3', AttendanceStatus.present, null, null),
    ]);

    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('2 of 3 came'), findsOneWidget);
    expect(find.text('Laylo Karimova'), findsOneWidget);
    expect(find.text('Ill'), findsOneWidget);
    expect(find.text('2 more students'), findsOneWidget);
    expect(find.text('Save attendance'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Edit'), findsOneWidget);

    // Back home, the day is asked again and shows the register taken.
    lessons.homeJson = {
      ...lessons.homeJson!,
      'lessons': [
        {
          ...lessonJson(date: today, state: 'taken', attendance: {'present': 2, 'late': 0, 'absent': 1, 'excused': 0}),
          'courseId': 'c1',
          'courseName': 'English B1',
        },
      ],
    };
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(lessons.homeCalls, 2);
    expect(find.text('Register taken'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Attendance'), findsOneWidget);
  });

  testWidgets('leaving a register half filled in asks first', (tester) async {
    await pumpApp(tester, FakeAuth()..restored = account(), lessons: centreDay());
    await tester.tap(find.text('Take attendance'));
    await tester.pumpAndSettle();

    // Untouched: back simply goes back.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('My groups'), findsOneWidget);

    await tester.tap(find.text('Take attendance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('L').first);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Attendance not saved'), findsOneWidget);

    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.text('Late'), findsOneWidget, reason: 'the mark is still there');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('My groups'), findsOneWidget);
  });

  testWidgets('without the attendance permission a lesson is only shown', (tester) async {
    final grants = const Grants(all: false, permissions: {'myLessons.view'});
    await pumpApp(tester, FakeAuth()..restored = account(grants: grants), lessons: centreDay());

    expect(find.text('Take attendance'), findsNothing);
    await tester.tap(find.text('15:00–16:30 · 101-xona'));
    await tester.pumpAndSettle();

    expect(find.text('Register not taken'), findsOneWidget);
    expect(find.text('Bobur Toshev'), findsOneWidget);
    expect(find.text('Save attendance'), findsNothing);
    expect(find.text('Edit'), findsNothing);
  });

  testWidgets('a lesson still to come can be looked at, not marked', (tester) async {
    final lessons = centreDay(state: 'upcoming')..lessons[englishKey] = detailJson(state: 'upcoming');
    await pumpApp(tester, FakeAuth()..restored = account(), lessons: lessons);

    await tester.tap(find.text('Take attendance'));
    await tester.pumpAndSettle();
    expect(find.text('This lesson has not happened yet. Attendance is taken on the day.'), findsOneWidget);
    expect(find.text('Ali Valiyev'), findsOneWidget);
    expect(find.text('Save attendance'), findsNothing);
  });

  testWidgets('a group’s month: its squares, the arrows, and a date opening its lesson', (tester) async {
    final lessons = centreDay()
      ..calendars['2026-12'] = december()
      ..calendars['2026-11'] = november()
      ..lessons[const LessonKey(courseId: 'c2', sessionId: 's1', originalDate: '2026-12-01')] = detailJson(
        date: '2026-12-01',
        state: 'taken',
        marks: {'st1': ('present', null), 'st2': ('excused', 'Family'), 'st3': ('late', null)},
      );
    await pumpApp(tester, FakeAuth()..restored = account(), lessons: lessons);

    await tester.tap(find.text('Math A'));
    await tester.pumpAndSettle();
    expect(find.text('Math A'), findsOneWidget, reason: 'the group’s name heads its page');
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Tue'), findsOneWidget);
    expect(find.text('Thu'), findsOneWidget);
    expect(find.text('9/10'), findsOneWidget, reason: 'came, late included, of everyone marked');
    expect(find.text('Today 15:00'), findsOneWidget);
    expect(find.text('→ Dec 10'), findsOneWidget, reason: 'the square a moved lesson left');
    expect(find.text('← Dec 8'), findsOneWidget, reason: 'and where it went');
    expect(find.textContaining('attendance 90%'), findsOneWidget);
    expect(lessons.calendarMonths, [null], reason: 'the server decides what this month is');

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Not taken'), findsOneWidget);
    expect(lessons.calendarMonths.last, '2026-11');

    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();

    expect(find.text('Tuesday, December 1'), findsOneWidget);
    expect(find.text('2 of 3 came'), findsOneWidget);
    expect(find.text('Excused'), findsOneWidget);
    expect(find.text('Family'), findsOneWidget);
    expect(find.text('Unpaid'), findsOneWidget, reason: 'Excused comes off the month');
    expect(find.text('Late'), findsOneWidget);
  });

  testWidgets('Uzbek: the website’s words and dates', (tester) async {
    await pumpApp(tester, FakeAuth()..restored = account(), lessons: centreDay());
    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('O‘zbekcha'));
    await tester.pumpAndSettle();

    expect(find.text('Bugun, 3-dekabr'), findsOneWidget);
    expect(find.text('Davomat olish'), findsOneWidget);
    expect(find.text('3 o‘quvchi'), findsOneWidget);

    await tester.tap(find.text('Davomat olish'));
    await tester.pumpAndSettle();
    expect(find.text('Payshanba, 3-dekabr'), findsOneWidget);
    expect(find.text('Kch'), findsNWidgets(3));
    expect(find.text('Davomatni saqlash'), findsOneWidget);
  });
}
