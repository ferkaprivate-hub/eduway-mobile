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
}
