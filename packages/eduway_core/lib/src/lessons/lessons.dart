/// A course centre's lessons and attendance, as the API sends them
/// (`packages/contracts/src/schedules.ts` in the `project` folder).
///
/// Course centres only: the API refuses a private school on every route here,
/// whose teachers have a timetable and journal instead.
///
/// A lesson is one weekly slot (`sessionId`) on one date. Its identity on the
/// wire is `(sessionId, originalDate)`: the date the plan put it on, which
/// exists before anything is saved about the lesson and stays the same when
/// it is moved to another day. Lessons are worked out on the server from the
/// group's schedules, never stored ahead of time, so the app never has to ask
/// whether a lesson "exists yet".
library;

/// One student's mark on one lesson.
enum AttendanceStatus {
  present,
  absent,
  late,
  excused;

  /// Absent and excused: the student was not there. In a group billed by
  /// lessons such a lesson is either still paid for or taken off the month.
  bool get missed => this == absent || this == excused;

  /// Present and late both count as having come.
  bool get came => this == present || this == late;

  static AttendanceStatus? fromWire(Object? value) => value is String ? values.asNameMap()[value] : null;
}

/// Where a lesson stands today. Worked out by the server from the date and
/// its own clock, never by the phone, whose clock may be wrong.
enum LessonState {
  /// Attendance was saved.
  taken,

  /// Its date has passed and nobody marked it.
  notTaken,

  /// It is today and not marked yet.
  today,

  /// Still to come: attendance is taken on the day.
  upcoming,

  /// Its date passed before the schedule existed, so nobody could have
  /// marked it, and it is not reported as missing.
  unrecorded;

  static LessonState fromWire(Object? value) =>
      (value is String ? values.asNameMap()[value] : null) ?? LessonState.upcoming;
}

/// Who came to a lesson whose register was taken.
class AttendanceCounts {
  const AttendanceCounts({
    required this.present,
    required this.late,
    required this.absent,
    required this.excused,
    required this.total,
  });

  final int present;
  final int late;
  final int absent;
  final int excused;
  final int total;

  int get came => present + late;
  bool get everyoneCame => absent + excused == 0;

  factory AttendanceCounts.fromJson(Map<String, dynamic> json) => AttendanceCounts(
        present: _int(json['present']),
        late: _int(json['late']),
        absent: _int(json['absent']),
        excused: _int(json['excused']),
        total: _int(json['total']),
      );
}

/// Names one lesson: enough to open it, before anything about it has loaded.
class LessonKey {
  const LessonKey({required this.courseId, required this.sessionId, required this.originalDate});

  final String courseId;
  final String sessionId;

  /// `YYYY-MM-DD`: the date the plan put it on, whatever date it moved to.
  final String originalDate;

  String get path => '/courses/$courseId/lessons/$sessionId/$originalDate';

  @override
  bool operator ==(Object other) =>
      other is LessonKey &&
      other.courseId == courseId &&
      other.sessionId == sessionId &&
      other.originalDate == originalDate;

  @override
  int get hashCode => Object.hash(courseId, sessionId, originalDate);

  @override
  String toString() => 'LessonKey($courseId, $sessionId, $originalDate)';
}

/// One lesson on a group's calendar.
class CalendarLesson {
  const CalendarLesson({
    required this.sessionId,
    required this.scheduleId,
    required this.originalDate,
    required this.date,
    required this.color,
    required this.startTime,
    required this.endTime,
    required this.state,
    required this.moved,
    this.roomName,
    this.teacherName,
    this.attendance,
    this.reason,
  });

  final String sessionId;
  final String scheduleId;

  /// The date the plan put it on: half of the lesson's identity.
  final String originalDate;

  /// The date it actually falls on.
  final String date;

  /// An index into the palette schedules are drawn from; a schedule keeps its
  /// colour through a change.
  final int color;

  /// `HH:MM`, in the organization's own time.
  final String startTime;
  final String endTime;
  final String? roomName;
  final String? teacherName;
  final LessonState state;

  /// Who came, once the register is taken.
  final AttendanceCounts? attendance;

  /// Date, time, room or teacher differ from the plan.
  final bool moved;

  /// Why it was moved, if somebody said.
  final String? reason;

  bool get movedToAnotherDay => originalDate != date;

  LessonKey keyIn(String courseId) => LessonKey(courseId: courseId, sessionId: sessionId, originalDate: originalDate);

  factory CalendarLesson.fromJson(Map<String, dynamic> json) {
    final attendance = json['attendance'];
    return CalendarLesson(
      sessionId: json['sessionId'] as String,
      scheduleId: json['scheduleId'] as String? ?? '',
      originalDate: json['originalDate'] as String,
      date: json['date'] as String? ?? json['originalDate'] as String,
      color: _int(json['color']),
      startTime: json['startTime'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      roomName: json['roomName'] as String?,
      teacherName: json['teacherName'] as String?,
      state: LessonState.fromWire(json['state']),
      attendance: attendance is Map<String, dynamic> ? AttendanceCounts.fromJson(attendance) : null,
      moved: json['moved'] == true,
      reason: json['reason'] as String?,
    );
  }
}

/// A date a lesson left, drawn crossed out and pointing at where it went.
class MovedAway {
  const MovedAway({required this.sessionId, required this.originalDate, required this.movedTo, required this.color});

  final String sessionId;
  final String originalDate;
  final String movedTo;
  final int color;

  LessonKey keyIn(String courseId) => LessonKey(courseId: courseId, sessionId: sessionId, originalDate: originalDate);

  factory MovedAway.fromJson(Map<String, dynamic> json) => MovedAway(
        sessionId: json['sessionId'] as String,
        originalDate: json['originalDate'] as String,
        movedTo: json['movedTo'] as String,
        color: _int(json['color']),
      );
}

/// A month of one group's lessons.
class CalendarMonth {
  const CalendarMonth({
    required this.month,
    required this.today,
    required this.lessons,
    required this.movedAway,
    required this.lessonCount,
    required this.heldCount,
    required this.notTakenCount,
    this.firstMonth,
    this.lastMonth,
    this.attendancePercent,
  });

  /// `YYYY-MM`.
  final String month;

  /// The organization's today, `YYYY-MM-DD`.
  final String today;

  /// How far back and on the month arrows go; both null when the group has
  /// no schedule at all.
  final String? firstMonth;
  final String? lastMonth;

  final List<CalendarLesson> lessons;
  final List<MovedAway> movedAway;

  final int lessonCount;
  final int heldCount;
  final int notTakenCount;

  /// Came (late included) out of everyone marked; null with nothing marked.
  final int? attendancePercent;

  bool get hasSchedule => firstMonth != null;
  bool get canGoBack => firstMonth != null && month.compareTo(firstMonth!) > 0;
  bool get canGoOn => lastMonth != null && month.compareTo(lastMonth!) < 0;

  factory CalendarMonth.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] is Map<String, dynamic> ? json['summary'] as Map<String, dynamic> : const {};
    return CalendarMonth(
      month: json['month'] as String,
      today: json['today'] as String,
      firstMonth: json['firstMonth'] as String?,
      lastMonth: json['lastMonth'] as String?,
      lessons: _list(json['lessons'], CalendarLesson.fromJson),
      movedAway: _list(json['movedAway'], MovedAway.fromJson),
      lessonCount: _int(summary['lessons']),
      heldCount: _int(summary['held']),
      notTakenCount: _int(summary['notTaken']),
      attendancePercent: summary['attendancePercent'] is num ? (summary['attendancePercent'] as num).round() : null,
    );
  }
}

/// One of the teacher's lessons today.
class MyLesson extends CalendarLesson {
  const MyLesson({
    required this.courseId,
    required this.courseName,
    required super.sessionId,
    required super.scheduleId,
    required super.originalDate,
    required super.date,
    required super.color,
    required super.startTime,
    required super.endTime,
    required super.state,
    required super.moved,
    super.roomName,
    super.teacherName,
    super.attendance,
    super.reason,
  });

  final String courseId;
  final String courseName;

  LessonKey get key => keyIn(courseId);

  factory MyLesson.fromJson(Map<String, dynamic> json) {
    final lesson = CalendarLesson.fromJson(json);
    return MyLesson(
      courseId: json['courseId'] as String,
      courseName: json['courseName'] as String? ?? '',
      sessionId: lesson.sessionId,
      scheduleId: lesson.scheduleId,
      originalDate: lesson.originalDate,
      date: lesson.date,
      color: lesson.color,
      startTime: lesson.startTime,
      endTime: lesson.endTime,
      roomName: lesson.roomName,
      teacherName: lesson.teacherName,
      state: lesson.state,
      attendance: lesson.attendance,
      moved: lesson.moved,
      reason: lesson.reason,
    );
  }
}

/// A group the teacher teaches.
class MyGroup {
  const MyGroup({required this.id, required this.name, required this.studentCount});

  final String id;
  final String name;
  final int studentCount;

  factory MyGroup.fromJson(Map<String, dynamic> json) => MyGroup(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        studentCount: _int(json['studentCount']),
      );
}

/// A teacher's day: their own lessons today and the groups they teach. Only
/// ever their own; the server answers *not found* to anyone else's group.
class MyLessons {
  const MyLessons({required this.today, required this.lessons, required this.groups});

  /// The organization's today, `YYYY-MM-DD`.
  final String today;
  final List<MyLesson> lessons;
  final List<MyGroup> groups;

  factory MyLessons.fromJson(Map<String, dynamic> json) => MyLessons(
        today: json['today'] as String,
        lessons: _list(json['lessons'], MyLesson.fromJson),
        groups: _list(json['groups'], MyGroup.fromJson),
      );
}

/// One student on an open lesson's register.
class LessonStudent {
  const LessonStudent({required this.studentId, required this.fullName, this.status, this.reason, this.charged});

  final String studentId;
  final String fullName;

  /// Null until attendance is saved.
  final AttendanceStatus? status;
  final String? reason;

  /// A missed lesson in a group billed by lessons: true when it is still paid
  /// for, false when it comes off the month. Null for anyone who came.
  final bool? charged;

  factory LessonStudent.fromJson(Map<String, dynamic> json) => LessonStudent(
        studentId: json['studentId'] as String,
        fullName: json['fullName'] as String? ?? '',
        status: AttendanceStatus.fromWire(json['status']),
        reason: json['reason'] as String?,
        charged: json['charged'] as bool?,
      );
}

/// One lesson, open: who was in the group that day, and their marks.
class LessonDetail {
  const LessonDetail({
    required this.today,
    required this.courseId,
    required this.courseName,
    required this.lesson,
    required this.scheduleStatus,
    required this.students,
    required this.billedByLesson,
    required this.canCharge,
    this.recordedAt,
    this.recordedByName,
  });

  final String today;
  final String courseId;
  final String courseName;
  final CalendarLesson lesson;

  /// `upcoming`, `running` or `ended`.
  final String scheduleStatus;

  /// Who was in the group on the lesson's date, plus anyone already marked.
  final List<LessonStudent> students;

  /// When the register was saved, and by whom.
  final DateTime? recordedAt;
  final String? recordedByName;

  /// The centre bills by lessons (Kunlik) and the group has lesson days: a
  /// missed lesson is then either still paid for or taken off the month.
  final bool billedByLesson;

  /// Whether this person may switch that. Never a teacher account: a teacher
  /// marks the lesson and the default stands (Absent is paid for, Excused is not).
  final bool canCharge;

  LessonKey get key => lesson.keyIn(courseId);

  bool get isTaken => lesson.state == LessonState.taken;
  bool get isFuture => lesson.state == LessonState.upcoming;

  factory LessonDetail.fromJson(Map<String, dynamic> json) {
    final recordedAt = json['recordedAt'];
    return LessonDetail(
      today: json['today'] as String,
      courseId: json['courseId'] as String,
      courseName: json['courseName'] as String? ?? '',
      lesson: CalendarLesson.fromJson(json['lesson'] as Map<String, dynamic>),
      scheduleStatus: json['scheduleStatus'] as String? ?? 'running',
      students: _list(json['students'], LessonStudent.fromJson),
      recordedAt: recordedAt is String ? DateTime.tryParse(recordedAt) : null,
      recordedByName: json['recordedByName'] as String?,
      billedByLesson: json['billingType'] == 'daily',
      canCharge: json['canCharge'] == true,
    );
  }
}

/// One line of a register being saved.
class AttendanceEntry {
  const AttendanceEntry({required this.studentId, required this.status, this.reason, this.charged});

  final String studentId;
  final AttendanceStatus status;
  final String? reason;

  /// Sent only by someone who may switch it ([LessonDetail.canCharge]);
  /// otherwise the server applies the default.
  final bool? charged;

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'status': status.name,
        'reason': (reason == null || reason!.trim().isEmpty) ? null : reason!.trim(),
        'charged': ?charged,
      };
}

/// The default for a missed lesson: Absent is still paid for, Excused is not.
bool? defaultCharge(AttendanceStatus status) => status.missed ? status == AttendanceStatus.absent : null;

int _int(Object? value) => value is num ? value.toInt() : 0;

List<T> _list<T>(Object? value, T Function(Map<String, dynamic>) read) =>
    value is List ? [for (final item in value) if (item is Map<String, dynamic>) read(item)] : <T>[];
