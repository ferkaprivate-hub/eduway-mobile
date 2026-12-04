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

  @override
  String get today => 'Bugun';

  @override
  String get noneToday => 'Bugun dars yo‘q.';

  @override
  String get myGroups => 'Mening guruhlarim';

  @override
  String studentCount(int count) {
    return '$count o‘quvchi';
  }

  @override
  String get noGroupsTitle => 'Hali guruh yo‘q';

  @override
  String get noGroupsBody =>
      'Sizga biriktirilgan guruhlar shu yerda ko‘rinadi.';

  @override
  String get takeAttendance => 'Davomat olish';

  @override
  String get attendance => 'Davomat';

  @override
  String get registerTaken => 'Davomat olingan';

  @override
  String get registerNotTaken => 'Davomat olinmagan';

  @override
  String get notTaken => 'Olinmagan';

  @override
  String get notTakenShort => 'Yo‘q';

  @override
  String get noScheduleTitle => 'Hali dars jadvali yo‘q';

  @override
  String get noScheduleBody =>
      'Jadval qo‘shilgach, shu yerda oylik kalendar va davomat ko‘rinadi.';

  @override
  String get noLessonsInMonth => 'Bu oyda dars yo‘q';

  @override
  String get previousMonth => 'Oldingi oy';

  @override
  String get nextMonth => 'Keyingi oy';

  @override
  String lessonsOnDay(int count) {
    return '$count ta dars';
  }

  @override
  String monthLessons(int count) {
    return '$count ta dars';
  }

  @override
  String monthHeld(int count) {
    return '$count tasi o‘tdi';
  }

  @override
  String monthAttendance(int percent) {
    return 'davomat $percent%';
  }

  @override
  String monthNotTaken(int count) {
    return '$count ta olinmagan';
  }

  @override
  String get legendAllCame => 'Hammasi kelgan';

  @override
  String get legendSomeMissed => 'Kimdir kelmagan';

  @override
  String get legendNotTaken => 'Davomat olinmagan';

  @override
  String get legendMoved => 'Ko‘chirilgan';

  @override
  String get statusPresent => 'Kelgan';

  @override
  String get statusAbsent => 'Kelmagan';

  @override
  String get statusLate => 'Kechikkan';

  @override
  String get statusExcused => 'Sababli';

  @override
  String get initialPresent => 'K';

  @override
  String get initialAbsent => 'Y';

  @override
  String get initialLate => 'Kch';

  @override
  String get initialExcused => 'S';

  @override
  String get markAllPresent => 'Hammasi kelgan';

  @override
  String get reasonPlaceholder => 'Kasallik, oilaviy sabab…';

  @override
  String get saveAttendance => 'Davomatni saqlash';

  @override
  String get saved => 'Saqlandi';

  @override
  String get edit => 'Tahrirlash';

  @override
  String get cancel => 'Bekor qilish';

  @override
  String cameOf(int came, int total) {
    return '$came / $total keldi';
  }

  @override
  String everyone(int count) {
    return 'Hammasi: $count o‘quvchi';
  }

  @override
  String others(int count) {
    return 'Yana $count o‘quvchi';
  }

  @override
  String get noStudents => 'Bu kuni guruhda o‘quvchi bo‘lmagan.';

  @override
  String get futureLesson =>
      'Bu dars hali bo‘lmagan. Davomat o‘sha kuni olinadi.';

  @override
  String movedFrom(String date) {
    return '${date}dan ko‘chirilgan';
  }

  @override
  String get charged => 'To‘lanadi';

  @override
  String get uncharged => 'To‘lanmaydi';

  @override
  String get chargedHint => 'Oylik to‘lovda hisoblanadi.';

  @override
  String get unchargedHint => 'Oylik to‘lovdan ayiriladi.';

  @override
  String get unsavedTitle => 'Davomat saqlanmadi';

  @override
  String get unsavedBody => 'Hozir chiqsangiz, belgilaganlaringiz saqlanmaydi.';

  @override
  String get stay => 'Qolish';

  @override
  String get leave => 'Chiqish';
}
