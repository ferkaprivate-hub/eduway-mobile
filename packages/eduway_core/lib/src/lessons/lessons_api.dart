import '../api/api_client.dart';
import 'lessons.dart';

/// A course centre teacher's lessons and attendance: the same routes the
/// website's *My lessons* page uses.
///
/// The server limits a teacher account to groups that name them (on the
/// group, a schedule or a single lesson) and answers *not found* to anything
/// else, whatever the app asks for.
class LessonsApi {
  LessonsApi(this._api);

  final ApiClient _api;

  /// Today's lessons and the groups the teacher teaches (`myLessons.view`).
  Future<MyLessons> myLessons() async => MyLessons.fromJson(await _api.get('/my-lessons') as Map<String, dynamic>);

  /// One group's lessons in [month] (`YYYY-MM`); the current month when null.
  Future<CalendarMonth> calendar(String courseId, {String? month}) async =>
      CalendarMonth.fromJson(await _api.get('/courses/$courseId/calendar', query: {'month': ?month}) as Map<String, dynamic>);

  /// One lesson, open: who was in the group that day, and their marks.
  Future<LessonDetail> lesson(LessonKey key) async =>
      LessonDetail.fromJson(await _api.get(key.path) as Map<String, dynamic>);

  /// Saves the whole register (`myLessons.attendance`). The server refuses a
  /// lesson that is still to come. Answers with the lesson as now saved.
  Future<LessonDetail> saveAttendance(LessonKey key, List<AttendanceEntry> entries) async {
    final result = await _api.put('${key.path}/attendance', {
      'entries': [for (final e in entries) e.toJson()],
    }) as Map<String, dynamic>;
    return LessonDetail.fromJson(result['lesson'] as Map<String, dynamic>);
  }
}
