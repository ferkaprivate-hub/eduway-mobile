// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appTitle => 'EduWay O‘qituvchi';

  @override
  String get signInTitle => 'Kirish';

  @override
  String get signInSubtitle =>
      'Maktabingiz yoki markazingiz bergan telefon raqam va parol bilan kiring.';

  @override
  String get phone => 'Telefon raqam';

  @override
  String get phoneHint => '90 123 45 67';

  @override
  String get password => 'Parol';

  @override
  String get showPassword => 'Parolni ko‘rsatish';

  @override
  String get hidePassword => 'Parolni yashirish';

  @override
  String get signIn => 'Kirish';

  @override
  String get required => 'Shu maydonni to‘ldiring.';

  @override
  String get networkError =>
      'Serverga ulanib bo‘lmadi. Internetni tekshirib, qayta urinib ko‘ring.';

  @override
  String get tryAgain => 'Qayta urinish';

  @override
  String get newPasswordTitle => 'O‘z parolingizni o‘rnating';

  @override
  String get newPasswordBody =>
      'Sizga berilgan parol o‘z parolingizni o‘rnatguningizcha ishlaydi. Kamida 10 ta belgidan foydalaning.';

  @override
  String get givenPassword => 'Sizga berilgan parol';

  @override
  String get newPassword => 'Yangi parol';

  @override
  String get repeatPassword => 'Yangi parolni takrorlang';

  @override
  String get passwordTooShort => 'Kamida 10 ta belgi.';

  @override
  String get passwordsDiffer => 'Parollar bir xil emas.';

  @override
  String get save => 'Saqlash';

  @override
  String get notTeacherTitle => 'Bu ilova o‘qituvchilar uchun';

  @override
  String get notTeacherBody =>
      'Siz o‘qituvchiniki bo‘lmagan hisob bilan kirdingiz. O‘qituvchilar kirish ma’lumotlarini saytdagi O‘qituvchilar sahifasidan oladi.';

  @override
  String get signOut => 'Chiqish';

  @override
  String hello(String name) {
    return 'Salom, $name';
  }

  @override
  String get courseCentre => 'O‘quv markazi';

  @override
  String get privateSchool => 'Xususiy maktab';

  @override
  String get lessonsSoon => 'Darslaringiz shu yerda ko‘rinadi.';

  @override
  String get language => 'Til';
}
