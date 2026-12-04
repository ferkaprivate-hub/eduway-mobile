import 'package:eduway_core/eduway_core.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

// ── Dates ───────────────────────────────────────────────────────────────────
//
// Dates arrive as `YYYY-MM-DD` in the organization's own calendar, and are
// worked with as dates, never as moments: turning one into a local midnight
// and back is how the website once showed every due date a day early.
//
// Month and weekday names are written out here, as the website does, rather
// than taken from a locale library: the website's Uzbek is "3-dekabr", and
// what a library ships for Uzbek differs from it.

const _uzMonths = [
  'yanvar', 'fevral', 'mart', 'aprel', 'may', 'iyun',
  'iyul', 'avgust', 'sentabr', 'oktabr', 'noyabr', 'dekabr',
];
const _uzMonthsShort = ['yan', 'fev', 'mar', 'apr', 'may', 'iyn', 'iyl', 'avg', 'sen', 'okt', 'noy', 'dek'];
const _ruMonths = [
  'январь', 'февраль', 'март', 'апрель', 'май', 'июнь',
  'июль', 'август', 'сентябрь', 'октябрь', 'ноябрь', 'декабрь',
];
const _ruMonthsOf = [
  'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
  'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря',
];
const _ruMonthsShort = ['янв', 'фев', 'мар', 'апр', 'мая', 'июн', 'июл', 'авг', 'сен', 'окт', 'ноя', 'дек'];
const _enMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Monday first, as the API numbers them (1–7).
const _weekdays = {
  'uz': ['Dushanba', 'Seshanba', 'Chorshanba', 'Payshanba', 'Juma', 'Shanba', 'Yakshanba'],
  'ru': ['Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота', 'Воскресенье'],
  'en': ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
};

String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// The language on screen.
String languageOf(BuildContext context) => Localizations.localeOf(context).languageCode;

/// `2026-12-03` → year, month and day, with no clock or zone involved.
(int, int, int) _parts(String iso) =>
    (int.parse(iso.substring(0, 4)), int.parse(iso.substring(5, 7)), int.parse(iso.substring(8, 10)));

/// 1 (Monday) to 7 (Sunday).
int weekdayOf(String iso) {
  final (y, m, d) = _parts(iso);
  return DateTime.utc(y, m, d).weekday;
}

/// The Monday of the week [iso] falls in.
String mondayOf(String iso) {
  final (y, m, d) = _parts(iso);
  final date = DateTime.utc(y, m, d).subtract(Duration(days: DateTime.utc(y, m, d).weekday - 1));
  return _isoDay(date);
}

String _isoDay(DateTime utc) =>
    '${utc.year.toString().padLeft(4, '0')}-${utc.month.toString().padLeft(2, '0')}-${utc.day.toString().padLeft(2, '0')}';

/// `2026-12` plus [delta] months, as string math.
String addMonths(String month, int delta) {
  final index = int.parse(month.substring(0, 4)) * 12 + int.parse(month.substring(5, 7)) - 1 + delta;
  return '${(index ~/ 12).toString().padLeft(4, '0')}-${(index % 12 + 1).toString().padLeft(2, '0')}';
}

/// `3-dekabr` / `3 декабря` / `December 3`.
String formatDayMonth(String language, String iso) {
  final (_, m, d) = _parts(iso);
  return switch (language) {
    'uz' => '$d-${_uzMonths[m - 1]}',
    'ru' => '$d ${_ruMonthsOf[m - 1]}',
    _ => '${_enMonths[m - 1]} $d',
  };
}

/// `3-dek` / `3 дек` / `Dec 3`, for a calendar square.
String formatDayMonthShort(String language, String iso) {
  final (_, m, d) = _parts(iso);
  return switch (language) {
    'uz' => '$d-${_uzMonthsShort[m - 1]}',
    'ru' => '$d ${_ruMonthsShort[m - 1]}',
    _ => '${_enMonths[m - 1].substring(0, 3)} $d',
  };
}

/// `Dekabr 2026` / `Декабрь 2026` / `December 2026`, from `2026-12`.
String formatMonth(String language, String month) {
  final y = int.parse(month.substring(0, 4));
  final m = int.parse(month.substring(5, 7));
  return switch (language) {
    'uz' => '${_capitalize(_uzMonths[m - 1])} $y',
    'ru' => '${_capitalize(_ruMonths[m - 1])} $y',
    _ => '${_enMonths[m - 1]} $y',
  };
}

/// `Chorshanba` / `Среда` / `Wednesday`.
String weekdayName(String language, int weekday) => (_weekdays[language] ?? _weekdays['en']!)[weekday - 1];

/// The first syllable, as the website shortens them: `Dus`, `Пон`, `Mon`.
String weekdayShort(String language, int weekday) => weekdayName(language, weekday).substring(0, 3);

/// `Chorshanba, 3-dekabr`.
String formatLessonDay(String language, String iso) =>
    '${weekdayName(language, weekdayOf(iso))}, ${formatDayMonth(language, iso)}';

/// A moment from the server (UTC), shown in the phone's own time: `3-dekabr, 15:20`.
String formatDateTime(String language, DateTime moment) {
  final local = moment.toLocal();
  final time = '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  return '${formatDayMonth(language, _isoDay(DateTime.utc(local.year, local.month, local.day)))}, $time';
}

// ── Colours ─────────────────────────────────────────────────────────────────

/// The palette a schedule's `color` indexes, the website's strong shades
/// (Tailwind 500), which read on light and dark alike.
const _palette = [
  Color(0xFF0EA5E9), // sky
  Color(0xFF8B5CF6), // violet
  Color(0xFFF59E0B), // amber
  Color(0xFF10B981), // emerald
  Color(0xFFF43F5E), // rose
  Color(0xFF14B8A6), // teal
  Color(0xFF6366F1), // indigo
  Color(0xFFF97316), // orange
];

Color scheduleColor(int index) => _palette[index.abs() % _palette.length];

const green = Color(0xFF10B981);
const amber = Color(0xFFF59E0B);
const rose = Color(0xFFF43F5E);
const sky = Color(0xFF0EA5E9);
const violet = Color(0xFF8B5CF6);

/// A tinted surface, its edge, and text that reads on it, in either theme.
class Tone {
  const Tone({required this.background, required this.border, required this.text});

  final Color background;
  final Color border;
  final Color text;

  factory Tone.of(BuildContext context, Color base) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final hsl = HSLColor.fromColor(base);
    return Tone(
      background: base.withValues(alpha: dark ? 0.22 : 0.10),
      border: base.withValues(alpha: dark ? 0.55 : 0.35),
      text: hsl.withLightness(dark ? 0.78 : 0.32).toColor(),
    );
  }

  /// The theme's own quiet grey, for what needs no colour.
  factory Tone.neutral(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tone(background: scheme.surfaceContainerHighest, border: scheme.outlineVariant, text: scheme.onSurfaceVariant);
  }
}

Color statusColor(AttendanceStatus status) => switch (status) {
      AttendanceStatus.present => green,
      AttendanceStatus.late => amber,
      AttendanceStatus.excused => sky,
      AttendanceStatus.absent => rose,
    };

String statusLabel(AppLocalizations t, AttendanceStatus status) => switch (status) {
      AttendanceStatus.present => t.statusPresent,
      AttendanceStatus.absent => t.statusAbsent,
      AttendanceStatus.late => t.statusLate,
      AttendanceStatus.excused => t.statusExcused,
    };

/// The register's button letters: `K`, `Y`, `Kch`, `S` in Uzbek.
String statusInitial(AppLocalizations t, AttendanceStatus status) => switch (status) {
      AttendanceStatus.present => t.initialPresent,
      AttendanceStatus.absent => t.initialAbsent,
      AttendanceStatus.late => t.initialLate,
      AttendanceStatus.excused => t.initialExcused,
    };

// ── Small pieces ────────────────────────────────────────────────────────────

/// A schedule's colour dot.
class ColorDot extends StatelessWidget {
  const ColorDot(this.color, {super.key, this.size = 10});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

/// A rounded label: a status, a lesson's state.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, required this.tone});

  final String text;
  final Tone tone;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: tone.background,
          border: Border.all(color: tone.border),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(text, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: tone.text)),
      );
}

/// Whether a missed lesson is still paid for, in a group billed by lessons.
/// Shown, never switched: only staff switch it, from the website.
class ChargePill extends StatelessWidget {
  const ChargePill({super.key, required this.charged});

  final bool charged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Tooltip(
      message: charged ? t.chargedHint : t.unchargedHint,
      child: Pill(charged ? t.charged : t.uncharged, tone: charged ? Tone.neutral(context) : Tone.of(context, violet)),
    );
  }
}

/// A big quiet message in place of content: nothing here yet.
class EmptyMessage extends StatelessWidget {
  const EmptyMessage({super.key, required this.icon, required this.title, this.body});

  final IconData icon;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          Icon(icon, size: 40, color: scheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(title, style: text.titleMedium, textAlign: TextAlign.center),
          if (body != null) ...[
            const SizedBox(height: 4),
            Text(body!, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant), textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
