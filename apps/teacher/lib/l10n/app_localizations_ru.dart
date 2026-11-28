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
}
