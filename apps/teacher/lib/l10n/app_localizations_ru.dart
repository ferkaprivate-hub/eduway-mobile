// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'EduWay Учитель';

  @override
  String get signInTitle => 'Вход';

  @override
  String get signInSubtitle =>
      'Войдите с номером телефона и паролем, которые выдала ваша школа или центр.';

  @override
  String get phone => 'Номер телефона';

  @override
  String get phoneHint => '90 123 45 67';

  @override
  String get password => 'Пароль';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get signIn => 'Войти';

  @override
  String get required => 'Заполните это поле.';

  @override
  String get networkError =>
      'Не удалось связаться с сервером. Проверьте интернет и попробуйте снова.';

  @override
  String get tryAgain => 'Повторить';

  @override
  String get newPasswordTitle => 'Придумайте свой пароль';

  @override
  String get newPasswordBody =>
      'Выданный пароль действует, пока вы не установите свой. Используйте не меньше 10 символов.';

  @override
  String get givenPassword => 'Выданный пароль';

  @override
  String get newPassword => 'Новый пароль';

  @override
  String get repeatPassword => 'Повторите новый пароль';

  @override
  String get passwordTooShort => 'Не меньше 10 символов.';

  @override
  String get passwordsDiffer => 'Пароли не совпадают.';

  @override
  String get save => 'Сохранить';

  @override
  String get notTeacherTitle => 'Это приложение для учителей';

  @override
  String get notTeacherBody =>
      'Вы вошли с учётной записью, которая не принадлежит учителю. Учителя получают данные для входа на странице «Учителя» на сайте.';

  @override
  String get signOut => 'Выйти';

  @override
  String hello(String name) {
    return 'Здравствуйте, $name';
  }

  @override
  String get courseCentre => 'Учебный центр';

  @override
  String get privateSchool => 'Частная школа';

  @override
  String get lessonsSoon => 'Здесь появятся ваши уроки.';

  @override
  String get language => 'Язык';

  @override
  String get today => 'Сегодня';

  @override
  String get noneToday => 'Сегодня занятий нет.';

  @override
  String get myGroups => 'Мои группы';

  @override
  String studentCount(int count) {
    return 'Учеников: $count';
  }

  @override
  String get noGroupsTitle => 'Групп пока нет';

  @override
  String get noGroupsBody => 'Назначенные вам группы появятся здесь.';

  @override
  String get takeAttendance => 'Отметить посещаемость';

  @override
  String get attendance => 'Посещаемость';

  @override
  String get registerTaken => 'Посещаемость отмечена';

  @override
  String get registerNotTaken => 'Посещаемость не отмечена';

  @override
  String get notTaken => 'Не отмечено';

  @override
  String get notTakenShort => 'Нет';

  @override
  String get noScheduleTitle => 'Расписания пока нет';

  @override
  String get noScheduleBody =>
      'Когда расписание будет добавлено, здесь появятся календарь на месяц и посещаемость.';

  @override
  String get noLessonsInMonth => 'В этом месяце занятий нет';

  @override
  String get previousMonth => 'Предыдущий месяц';

  @override
  String get nextMonth => 'Следующий месяц';

  @override
  String lessonsOnDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count занятия',
      many: '$count занятий',
      few: '$count занятия',
      one: '$count занятие',
    );
    return '$_temp0';
  }

  @override
  String monthLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count занятия',
      many: '$count занятий',
      few: '$count занятия',
      one: '$count занятие',
    );
    return '$_temp0';
  }

  @override
  String monthHeld(int count) {
    return '$count прошло';
  }

  @override
  String monthAttendance(int percent) {
    return 'посещаемость $percent%';
  }

  @override
  String monthNotTaken(int count) {
    return '$count не отмечено';
  }

  @override
  String get legendAllCame => 'Все пришли';

  @override
  String get legendSomeMissed => 'Кто-то отсутствовал';

  @override
  String get legendNotTaken => 'Посещаемость не отмечена';

  @override
  String get legendMoved => 'Перенесено';

  @override
  String get statusPresent => 'Был';

  @override
  String get statusAbsent => 'Не был';

  @override
  String get statusLate => 'Опоздал';

  @override
  String get statusExcused => 'По уважительной причине';

  @override
  String get initialPresent => 'П';

  @override
  String get initialAbsent => 'Н';

  @override
  String get initialLate => 'О';

  @override
  String get initialExcused => 'У';

  @override
  String get markAllPresent => 'Отметить всех';

  @override
  String get reasonPlaceholder => 'Болезнь, семейные обстоятельства…';

  @override
  String get saveAttendance => 'Сохранить посещаемость';

  @override
  String get saved => 'Сохранено';

  @override
  String get edit => 'Изменить';

  @override
  String get cancel => 'Отмена';

  @override
  String cameOf(int came, int total) {
    return 'Пришли $came из $total';
  }

  @override
  String everyone(int count) {
    return 'Все ученики: $count';
  }

  @override
  String others(int count) {
    return 'Ещё учеников: $count';
  }

  @override
  String get noStudents => 'В этот день в группе не было учеников.';

  @override
  String get futureLesson =>
      'Это занятие ещё не состоялось. Посещаемость отмечается в день занятия.';

  @override
  String movedFrom(String date) {
    return 'Перенесено с $date';
  }

  @override
  String get charged => 'Оплачивается';

  @override
  String get uncharged => 'Не оплачивается';

  @override
  String get chargedHint => 'Входит в оплату за месяц.';

  @override
  String get unchargedHint => 'Вычитается из оплаты за месяц.';

  @override
  String get unsavedTitle => 'Посещаемость не сохранена';

  @override
  String get unsavedBody => 'Если выйти сейчас, отметки не сохранятся.';

  @override
  String get stay => 'Остаться';

  @override
  String get leave => 'Выйти';
}
