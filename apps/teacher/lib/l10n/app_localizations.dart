import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uz'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'EduWay Teacher'**
  String get appTitle;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the phone number and password your school or centre gave you.'**
  String get signInSubtitle;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phone;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'90 123 45 67'**
  String get phoneHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Fill this in.'**
  String get required;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your internet connection and try again.'**
  String get networkError;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @newPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your own password'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'The password you were given works only until you choose your own. Use at least 10 characters.'**
  String get newPasswordBody;

  /// No description provided for @givenPassword.
  ///
  /// In en, this message translates to:
  /// **'Password you were given'**
  String get givenPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat the new password'**
  String get repeatPassword;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters.'**
  String get passwordTooShort;

  /// No description provided for @passwordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordsDiffer;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @notTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'This app is for teachers'**
  String get notTeacherTitle;

  /// No description provided for @notTeacherBody.
  ///
  /// In en, this message translates to:
  /// **'You signed in with an account that is not a teacher\'s. Teachers get their sign-in from the Teachers page on the website.'**
  String get notTeacherBody;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String hello(String name);

  /// No description provided for @courseCentre.
  ///
  /// In en, this message translates to:
  /// **'Course centre'**
  String get courseCentre;

  /// No description provided for @privateSchool.
  ///
  /// In en, this message translates to:
  /// **'Private school'**
  String get privateSchool;

  /// No description provided for @lessonsSoon.
  ///
  /// In en, this message translates to:
  /// **'Your lessons will appear here.'**
  String get lessonsSoon;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @noneToday.
  ///
  /// In en, this message translates to:
  /// **'No lessons today.'**
  String get noneToday;

  /// No description provided for @myGroups.
  ///
  /// In en, this message translates to:
  /// **'My groups'**
  String get myGroups;

  /// No description provided for @studentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 student} other{{count} students}}'**
  String studentCount(int count);

  /// No description provided for @noGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'No groups yet'**
  String get noGroupsTitle;

  /// No description provided for @noGroupsBody.
  ///
  /// In en, this message translates to:
  /// **'Groups you teach will appear here once they are assigned to you.'**
  String get noGroupsBody;

  /// No description provided for @takeAttendance.
  ///
  /// In en, this message translates to:
  /// **'Take attendance'**
  String get takeAttendance;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @registerTaken.
  ///
  /// In en, this message translates to:
  /// **'Register taken'**
  String get registerTaken;

  /// No description provided for @registerNotTaken.
  ///
  /// In en, this message translates to:
  /// **'Register not taken'**
  String get registerNotTaken;

  /// No description provided for @notTaken.
  ///
  /// In en, this message translates to:
  /// **'Not taken'**
  String get notTaken;

  /// No description provided for @notTakenShort.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get notTakenShort;

  /// No description provided for @noScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'No schedule yet'**
  String get noScheduleTitle;

  /// No description provided for @noScheduleBody.
  ///
  /// In en, this message translates to:
  /// **'Once a schedule is added, the monthly calendar and attendance appear here.'**
  String get noScheduleBody;

  /// No description provided for @noLessonsInMonth.
  ///
  /// In en, this message translates to:
  /// **'No lessons this month'**
  String get noLessonsInMonth;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @lessonsOnDay.
  ///
  /// In en, this message translates to:
  /// **'{count} lessons'**
  String lessonsOnDay(int count);

  /// No description provided for @monthLessons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String monthLessons(int count);

  /// No description provided for @monthHeld.
  ///
  /// In en, this message translates to:
  /// **'{count} held'**
  String monthHeld(int count);

  /// No description provided for @monthAttendance.
  ///
  /// In en, this message translates to:
  /// **'attendance {percent}%'**
  String monthAttendance(int percent);

  /// No description provided for @monthNotTaken.
  ///
  /// In en, this message translates to:
  /// **'{count} not taken'**
  String monthNotTaken(int count);

  /// No description provided for @legendAllCame.
  ///
  /// In en, this message translates to:
  /// **'Everyone came'**
  String get legendAllCame;

  /// No description provided for @legendSomeMissed.
  ///
  /// In en, this message translates to:
  /// **'Someone missed'**
  String get legendSomeMissed;

  /// No description provided for @legendNotTaken.
  ///
  /// In en, this message translates to:
  /// **'Attendance not taken'**
  String get legendNotTaken;

  /// No description provided for @legendMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved'**
  String get legendMoved;

  /// No description provided for @statusPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get statusPresent;

  /// No description provided for @statusAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get statusAbsent;

  /// No description provided for @statusLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get statusLate;

  /// No description provided for @statusExcused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get statusExcused;

  /// No description provided for @initialPresent.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get initialPresent;

  /// No description provided for @initialAbsent.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get initialAbsent;

  /// No description provided for @initialLate.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get initialLate;

  /// No description provided for @initialExcused.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get initialExcused;

  /// No description provided for @markAllPresent.
  ///
  /// In en, this message translates to:
  /// **'Mark all present'**
  String get markAllPresent;

  /// No description provided for @reasonPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Illness, family reason…'**
  String get reasonPlaceholder;

  /// No description provided for @saveAttendance.
  ///
  /// In en, this message translates to:
  /// **'Save attendance'**
  String get saveAttendance;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cameOf.
  ///
  /// In en, this message translates to:
  /// **'{came} of {total} came'**
  String cameOf(int came, int total);

  /// No description provided for @everyone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 student} other{All {count} students}}'**
  String everyone(int count);

  /// No description provided for @others.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more student} other{{count} more students}}'**
  String others(int count);

  /// No description provided for @noStudents.
  ///
  /// In en, this message translates to:
  /// **'No students were in the group on this date.'**
  String get noStudents;

  /// No description provided for @futureLesson.
  ///
  /// In en, this message translates to:
  /// **'This lesson has not happened yet. Attendance is taken on the day.'**
  String get futureLesson;

  /// No description provided for @movedFrom.
  ///
  /// In en, this message translates to:
  /// **'Moved from {date}'**
  String movedFrom(String date);

  /// No description provided for @charged.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get charged;

  /// No description provided for @uncharged.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get uncharged;

  /// No description provided for @chargedHint.
  ///
  /// In en, this message translates to:
  /// **'Still counts toward the month’s payment.'**
  String get chargedHint;

  /// No description provided for @unchargedHint.
  ///
  /// In en, this message translates to:
  /// **'Taken off the month’s payment.'**
  String get unchargedHint;

  /// No description provided for @unsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance not saved'**
  String get unsavedTitle;

  /// No description provided for @unsavedBody.
  ///
  /// In en, this message translates to:
  /// **'If you leave now, the marks you made will be lost.'**
  String get unsavedBody;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
