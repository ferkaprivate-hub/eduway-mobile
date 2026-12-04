// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'EduWay Teacher';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle =>
      'Use the phone number and password your school or centre gave you.';

  @override
  String get phone => 'Phone number';

  @override
  String get phoneHint => '90 123 45 67';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get required => 'Fill this in.';

  @override
  String get networkError =>
      'Could not reach the server. Check your internet connection and try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get newPasswordTitle => 'Choose your own password';

  @override
  String get newPasswordBody =>
      'The password you were given works only until you choose your own. Use at least 10 characters.';

  @override
  String get givenPassword => 'Password you were given';

  @override
  String get newPassword => 'New password';

  @override
  String get repeatPassword => 'Repeat the new password';

  @override
  String get passwordTooShort => 'At least 10 characters.';

  @override
  String get passwordsDiffer => 'The passwords do not match.';

  @override
  String get save => 'Save';

  @override
  String get notTeacherTitle => 'This app is for teachers';

  @override
  String get notTeacherBody =>
      'You signed in with an account that is not a teacher\'s. Teachers get their sign-in from the Teachers page on the website.';

  @override
  String get signOut => 'Sign out';

  @override
  String hello(String name) {
    return 'Hello, $name';
  }

  @override
  String get courseCentre => 'Course centre';

  @override
  String get privateSchool => 'Private school';

  @override
  String get lessonsSoon => 'Your lessons will appear here.';

  @override
  String get language => 'Language';

  @override
  String get today => 'Today';

  @override
  String get noneToday => 'No lessons today.';

  @override
  String get myGroups => 'My groups';

  @override
  String studentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String get noGroupsTitle => 'No groups yet';

  @override
  String get noGroupsBody =>
      'Groups you teach will appear here once they are assigned to you.';

  @override
  String get takeAttendance => 'Take attendance';

  @override
  String get attendance => 'Attendance';

  @override
  String get registerTaken => 'Register taken';

  @override
  String get registerNotTaken => 'Register not taken';

  @override
  String get notTaken => 'Not taken';

  @override
  String get notTakenShort => 'None';

  @override
  String get noScheduleTitle => 'No schedule yet';

  @override
  String get noScheduleBody =>
      'Once a schedule is added, the monthly calendar and attendance appear here.';

  @override
  String get noLessonsInMonth => 'No lessons this month';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String lessonsOnDay(int count) {
    return '$count lessons';
  }

  @override
  String monthLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String monthHeld(int count) {
    return '$count held';
  }

  @override
  String monthAttendance(int percent) {
    return 'attendance $percent%';
  }

  @override
  String monthNotTaken(int count) {
    return '$count not taken';
  }

  @override
  String get legendAllCame => 'Everyone came';

  @override
  String get legendSomeMissed => 'Someone missed';

  @override
  String get legendNotTaken => 'Attendance not taken';

  @override
  String get legendMoved => 'Moved';

  @override
  String get statusPresent => 'Present';

  @override
  String get statusAbsent => 'Absent';

  @override
  String get statusLate => 'Late';

  @override
  String get statusExcused => 'Excused';

  @override
  String get initialPresent => 'P';

  @override
  String get initialAbsent => 'A';

  @override
  String get initialLate => 'L';

  @override
  String get initialExcused => 'E';

  @override
  String get markAllPresent => 'Mark all present';

  @override
  String get reasonPlaceholder => 'Illness, family reason…';

  @override
  String get saveAttendance => 'Save attendance';

  @override
  String get saved => 'Saved';

  @override
  String get edit => 'Edit';

  @override
  String get cancel => 'Cancel';

  @override
  String cameOf(int came, int total) {
    return '$came of $total came';
  }

  @override
  String everyone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count students',
      one: '1 student',
    );
    return '$_temp0';
  }

  @override
  String others(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more students',
      one: '1 more student',
    );
    return '$_temp0';
  }

  @override
  String get noStudents => 'No students were in the group on this date.';

  @override
  String get futureLesson =>
      'This lesson has not happened yet. Attendance is taken on the day.';

  @override
  String movedFrom(String date) {
    return 'Moved from $date';
  }

  @override
  String get charged => 'Paid';

  @override
  String get uncharged => 'Unpaid';

  @override
  String get chargedHint => 'Still counts toward the month’s payment.';

  @override
  String get unchargedHint => 'Taken off the month’s payment.';

  @override
  String get unsavedTitle => 'Attendance not saved';

  @override
  String get unsavedBody =>
      'If you leave now, the marks you made will be lost.';

  @override
  String get stay => 'Stay';

  @override
  String get leave => 'Leave';
}
