import 'package:eduway_core/eduway_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../lessons_ui.dart';
import '../state.dart';
import '../widgets.dart';
import 'lesson_screen.dart';

/// One group's month of lessons, and the way in to each register: the
/// website's attendance calendar.
class GroupScreen extends ConsumerStatefulWidget {
  const GroupScreen({super.key, required this.courseId, required this.name});

  final String courseId;
  final String name;

  @override
  ConsumerState<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends ConsumerState<GroupScreen> {
  /// Null is the server's current month, so the phone's clock never decides it.
  String? _month;

  /// The month on screen, kept while the next one loads so the page does not
  /// blank out at every arrow.
  CalendarMonth? _shown;

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(calendarProvider((widget.courseId, _month)));
    _shown = month.value ?? _shown;
    final shown = _shown;

    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            try {
              ref.invalidate(calendarProvider((widget.courseId, _month)));
              await ref.read(calendarProvider((widget.courseId, _month)).future);
            } catch (_) {}
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (month.hasError && !month.isLoading)
                LoadFailed(
                  error: month.error!,
                  onRetry: () => ref.invalidate(calendarProvider((widget.courseId, _month))),
                )
              else if (shown == null)
                const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
              else if (!shown.hasSchedule)
                EmptyMessage(
                  icon: Icons.calendar_month_outlined,
                  title: AppLocalizations.of(context).noScheduleTitle,
                  body: AppLocalizations.of(context).noScheduleBody,
                )
              else
                _Month(
                  month: shown,
                  loading: month.isLoading,
                  onMonth: (m) => setState(() => _month = m),
                  onPick: (date) => _pick(context, shown, date),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// A date's lesson opens; two on one date ask which; a crossed-out date
  /// opens the lesson that left it, wherever it went.
  Future<void> _pick(BuildContext context, CalendarMonth month, String date) async {
    final here = month.lessons.where((l) => l.date == date).toList();
    LessonKey? key;
    if (here.length == 1) {
      key = here.single.keyIn(widget.courseId);
    } else if (here.length > 1) {
      key = await showModalBottomSheet<LessonKey>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(formatLessonDay(languageOf(context), date), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final lesson in here)
                ListTile(
                  leading: ColorDot(scheduleColor(lesson.color), size: 12),
                  title: Text('${lesson.startTime}–${lesson.endTime}'),
                  subtitle: Text([?lesson.roomName, ?lesson.teacherName].join(' · ')),
                  onTap: () => Navigator.of(context).pop(lesson.keyIn(widget.courseId)),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    } else {
      for (final ghost in month.movedAway) {
        if (ghost.originalDate == date) key = ghost.keyIn(widget.courseId);
      }
    }
    if (key == null || !context.mounted) return;
    final chosen = key;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonScreen(lessonKey: chosen)));
  }
}

class _Month extends StatelessWidget {
  const _Month({required this.month, required this.loading, required this.onMonth, required this.onPick});

  final CalendarMonth month;
  final bool loading;
  final ValueChanged<String> onMonth;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final language = languageOf(context);
    final items = _itemsOf(month);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton.outlined(
              tooltip: t.previousMonth,
              onPressed: month.canGoBack && !loading ? () => onMonth(addMonths(month.month, -1)) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                formatMonth(language, month.month),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton.outlined(
              tooltip: t.nextMonth,
              onPressed: month.canGoOn && !loading ? () => onMonth(addMonths(month.month, 1)) : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        SizedBox(height: 12, child: loading ? const Center(child: LinearProgressIndicator()) : null),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Text(t.noLessonsInMonth, textAlign: TextAlign.center),
          )
        else
          _CalendarGrid(items: items, today: month.today, onPick: onPick),
        const SizedBox(height: 16),
        const Divider(height: 1),
        const SizedBox(height: 12),
        _Summary(month: month),
        const SizedBox(height: 8),
        const _Legend(),
      ],
    );
  }
}

/// What a date square needs about one thing on that date: a lesson, or the
/// crossed-out square a moved lesson left behind.
class _Item {
  const _Item({
    required this.date,
    required this.color,
    required this.startTime,
    this.state,
    this.attendance,
    this.movedFrom,
    this.movedTo,
  });

  final String date;
  final int color;
  final String startTime;

  /// Null on a square a lesson moved away from.
  final LessonState? state;
  final AttendanceCounts? attendance;
  final String? movedFrom;
  final String? movedTo;

  bool get isGhost => state == null;
}

List<_Item> _itemsOf(CalendarMonth month) => [
      for (final l in month.lessons)
        _Item(
          date: l.date,
          color: l.color,
          startTime: l.startTime,
          state: l.state,
          attendance: l.attendance,
          movedFrom: l.movedToAnotherDay ? l.originalDate : null,
        ),
      for (final g in month.movedAway) _Item(date: g.originalDate, color: g.color, startTime: '', movedTo: g.movedTo),
    ];

/// Only the weekdays with lessons get a column, so the month reads as a list
/// of real lesson days.
class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({required this.items, required this.today, required this.onPick});

  final List<_Item> items;
  final String today;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final language = languageOf(context);
    final columns = {for (final i in items) weekdayOf(i.date)}.toList()..sort();
    final weeks = {for (final i in items) mondayOf(i.date)}.toList()..sort();
    const gap = 6.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        // A full caption ("Not taken", "→ 18-dek") needs a square this wide;
        // narrower ones get the short one.
        final width = (constraints.maxWidth - gap * (columns.length - 1)) / columns.length;
        final roomy = width >= 84;

        Widget row(List<Widget> cells) => Padding(
              padding: const EdgeInsets.only(bottom: gap),
              child: Row(
                children: [
                  for (final (i, cell) in cells.indexed) ...[
                    if (i > 0) const SizedBox(width: gap),
                    Expanded(child: cell),
                  ],
                ],
              ),
            );

        return Column(
          children: [
            row([
              for (final day in columns)
                Text(
                  weekdayShort(language, day),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
            ]),
            for (final week in weeks)
              row([
                for (final day in columns)
                  () {
                    final here = items.where((i) => mondayOf(i.date) == week && weekdayOf(i.date) == day).toList();
                    if (here.isEmpty) return const SizedBox(height: 58);
                    final date = here.first.date;
                    return _DateTile(date: date, items: here, today: today, roomy: roomy, onTap: () => onPick(date));
                  }(),
              ]),
          ],
        );
      },
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({required this.date, required this.items, required this.today, required this.roomy, required this.onTap});

  final String date;
  final List<_Item> items;
  final String today;
  final bool roomy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final language = languageOf(context);
    final scheme = Theme.of(context).colorScheme;
    final lessons = items.where((i) => !i.isGhost).toList();
    final isToday = date == today;
    final single = lessons.length == 1 ? lessons.single : null;
    final ghost = lessons.isEmpty ? items.first : null;
    String dayOf(String iso) => int.parse(iso.substring(8)).toString();

    var tone = Tone(background: scheme.surface, border: scheme.outlineVariant, text: scheme.onSurfaceVariant);
    var caption = '';
    String? short;
    if (ghost != null) {
      tone = Tone.neutral(context);
      caption = ghost.movedTo != null ? '→ ${formatDayMonthShort(language, ghost.movedTo!)}' : '';
      short = ghost.movedTo != null ? '→ ${dayOf(ghost.movedTo!)}' : '';
    } else if (single != null) {
      switch (single.state) {
        case LessonState.taken:
          final counts = single.attendance;
          tone = Tone.of(context, counts == null || counts.everyoneCame ? green : amber);
          caption = '${counts?.came ?? 0}/${counts?.total ?? 0}';
        case LessonState.notTaken:
          tone = Tone.of(context, rose);
          caption = t.notTaken;
          short = t.notTakenShort;
        case LessonState.unrecorded:
          caption = single.startTime;
        default:
          if (single.movedFrom != null) {
            tone = Tone.of(context, violet);
            caption = '← ${formatDayMonthShort(language, single.movedFrom!)}';
            short = '← ${dayOf(single.movedFrom!)}';
          } else if (!isToday) {
            caption = single.startTime;
          }
      }
    } else {
      tone = Tone.of(context, lessons.any((l) => l.state == LessonState.notTaken) ? rose : violet);
      caption = t.lessonsOnDay(lessons.length);
      short = '×${lessons.length}';
    }
    if (isToday) {
      tone = Tone(background: scheme.primaryContainer, border: scheme.primary, text: scheme.onPrimaryContainer);
      if (single != null && single.state != LessonState.taken) {
        caption = '${t.today} ${single.startTime}';
        short = t.today;
      }
    }

    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: formatLessonDay(language, date),
      child: Material(
        color: tone.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tone.border, width: isToday ? 1.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 58,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          dayOf(date),
                          style: text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1,
                            color: ghost != null ? scheme.onSurfaceVariant : null,
                            decoration: ghost != null ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                      if (ghost == null)
                        for (final lesson in lessons)
                          Padding(
                            padding: const EdgeInsets.only(left: 2),
                            child: ColorDot(scheduleColor(lesson.color), size: 7),
                          ),
                    ],
                  ),
                  Text(
                    roomy ? caption : (short ?? caption),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    softWrap: false,
                    style: text.labelSmall?.copyWith(color: tone.text, fontWeight: FontWeight.w600, height: 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `12 lessons · 5 held · attendance 92% · 1 not taken`.
class _Summary extends StatelessWidget {
  const _Summary({required this.month});

  final CalendarMonth month;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyMedium;
    final percent = month.attendancePercent;
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: t.monthLessons(month.lessonCount)),
          const TextSpan(text: ' · '),
          TextSpan(text: t.monthHeld(month.heldCount)),
          if (percent != null) ...[
            const TextSpan(text: ' · '),
            TextSpan(text: t.monthAttendance(percent), style: TextStyle(color: Tone.of(context, green).text)),
          ],
          if (month.notTakenCount > 0) ...[
            const TextSpan(text: ' · '),
            TextSpan(text: t.monthNotTaken(month.notTakenCount), style: TextStyle(color: Tone.of(context, rose).text)),
          ],
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final entries = [
      (green, t.legendAllCame),
      (amber, t.legendSomeMissed),
      (rose, t.legendNotTaken),
      (scheme.outline, t.legendMoved),
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 4,
      children: [
        for (final (color, label) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 6),
              Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
      ],
    );
  }
}
