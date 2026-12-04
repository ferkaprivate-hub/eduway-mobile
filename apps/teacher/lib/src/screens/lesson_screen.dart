import 'package:eduway_core/eduway_core.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../lessons_ui.dart';
import '../state.dart';
import '../widgets.dart';

/// One student's line in a register being filled in.
typedef _Mark = ({AttendanceStatus status, String reason, bool? charged});

/// One lesson: see who came, or mark it, as the website's attendance window.
/// The students are the group as it was on that date.
class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.lessonKey});

  final LessonKey lessonKey;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  /// Which register the draft was made from: a new lesson, or a save coming
  /// back, starts a fresh one.
  String? _identity;
  Map<String, _Mark> _initial = const {};
  Map<String, _Mark> _draft = const {};
  bool _editing = false;
  bool _saving = false;
  String? _error;

  static Map<String, _Mark> _draftOf(LessonDetail detail) => {
        for (final s in detail.students)
          s.studentId: (
            status: s.status ?? AttendanceStatus.present,
            reason: s.reason ?? '',
            charged: s.charged ?? defaultCharge(s.status ?? AttendanceStatus.present),
          ),
      };

  void _adopt(LessonDetail detail) {
    final identity = '${detail.key.sessionId}|${detail.key.originalDate}|${detail.recordedAt?.toIso8601String() ?? ''}';
    if (identity == _identity) return;
    _identity = identity;
    _initial = _draftOf(detail);
    _draft = Map.of(_initial);
    _editing = false;
    _error = null;
  }

  void _set(String studentId, _Mark mark) => setState(() => _draft = {..._draft, studentId: mark});

  void _markAllPresent(LessonDetail detail) => setState(() {
        _draft = {
          for (final s in detail.students) s.studentId: (status: AttendanceStatus.present, reason: '', charged: null),
        };
      });

  Future<void> _save(LessonDetail detail) async {
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(lessonProvider(widget.lessonKey).notifier).save([
        for (final s in detail.students)
          if (_draft[s.studentId] case final mark?)
            AttendanceEntry(
              studentId: s.studentId,
              status: mark.status,
              // Only someone who did not come has anything to explain.
              reason: mark.status == AttendanceStatus.present ? null : mark.reason,
              // A teacher account never switches it: the default stands.
              charged: detail.canCharge ? mark.charged : null,
            ),
      ]);
      if (!mounted) return;
      setState(() => _editing = false);
      messenger.showSnackBar(SnackBar(content: Text(t.saved)));
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool> _confirmLeave() async {
    final t = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.unsavedTitle),
        content: Text(t.unsavedBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(t.stay)),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(t.leave)),
        ],
      ),
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final language = languageOf(context);
    final account = ref.watch(sessionProvider).value;
    final canMark = account?.can(const ['myLessons.attendance', 'groups.attendance']) ?? false;
    final lesson = ref.watch(lessonProvider(widget.lessonKey));
    final detail = lesson.value;
    if (detail != null) _adopt(detail);

    final taken = detail?.isTaken ?? false;
    final future = detail?.isFuture ?? false;
    final showRegister = detail != null && detail.students.isNotEmpty && !future && canMark && (!taken || _editing);
    final dirty = showRegister && !mapEquals(_draft, _initial);

    return PopScope(
      canPop: !dirty || _saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmLeave()) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(formatLessonDay(language, detail?.lesson.date ?? widget.lessonKey.originalDate)),
        ),
        body: SafeArea(
          child: switch (lesson) {
            AsyncValue(value: final detail?) => _body(context, detail, showRegister: showRegister, canMark: canMark),
            AsyncValue(:final error?) => LoadFailed(
                error: error,
                onRetry: () => ref.invalidate(lessonProvider(widget.lessonKey)),
              ),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
        bottomNavigationBar: detail == null ? null : _actions(context, detail, showRegister: showRegister, canMark: canMark),
      ),
    );
  }

  Widget _body(BuildContext context, LessonDetail detail, {required bool showRegister, required bool canMark}) {
    final t = AppLocalizations.of(context);
    final language = languageOf(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final lesson = detail.lesson;

    return RefreshIndicator(
      onRefresh: () async {
        if (_editing || (showRegister && !mapEquals(_draft, _initial))) return;
        try {
          ref.invalidate(lessonProvider(widget.lessonKey));
          await ref.read(lessonProvider(widget.lessonKey).future);
        } catch (_) {}
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Row(
            children: [
              ColorDot(scheduleColor(lesson.color), size: 12),
              const SizedBox(width: 8),
              Expanded(child: Text(detail.courseName, style: text.titleLarge)),
              if (lesson.date == detail.today) Pill(t.today, tone: Tone.of(context, sky)),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            ['${lesson.startTime}–${lesson.endTime}', ?lesson.roomName, ?lesson.teacherName].join(' · '),
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          if (detail.isFuture) _Banner(icon: Icons.schedule, text: t.futureLesson),
          if (lesson.moved && lesson.movedToAnotherDay)
            _Banner(
              icon: Icons.arrow_forward,
              text: [t.movedFrom(formatDayMonth(language, lesson.originalDate)), ?lesson.reason].join(' · '),
            ),
          if (detail.students.isEmpty)
            EmptyMessage(icon: Icons.groups_outlined, title: t.noStudents)
          else if (showRegister)
            ..._register(context, detail)
          else if (detail.isTaken)
            _Summary(detail: detail)
          else ...[
            // Not taken, and either still to come or not this person's to mark: who is on it.
            if (!detail.isFuture && !canMark)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(t.registerNotTaken, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              ),
            for (final s in detail.students)
              Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(s.fullName, style: text.bodyLarge)),
          ],
          if (_error != null) ...[const SizedBox(height: 12), ErrorLine(_error!)],
        ],
      ),
    );
  }

  List<Widget> _register(BuildContext context, LessonDetail detail) {
    final t = AppLocalizations.of(context);
    final counts = {for (final s in AttendanceStatus.values) s: 0};
    for (final mark in _draft.values) {
      counts[mark.status] = counts[mark.status]! + 1;
    }

    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Wrap(
              spacing: 10,
              runSpacing: 2,
              children: [
                for (final status in AttendanceStatus.values)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${counts[status]} ',
                          style: TextStyle(fontWeight: FontWeight.w700, color: Tone.of(context, statusColor(status)).text),
                        ),
                        TextSpan(text: statusLabel(t, status).toLowerCase()),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: _saving ? null : () => _markAllPresent(detail),
            icon: const Icon(Icons.done_all, size: 18),
            label: Text(t.markAllPresent),
          ),
        ],
      ),
      const SizedBox(height: 4),
      for (final (i, student) in detail.students.indexed)
        if (_draft[student.studentId] case final mark?) ...[
          if (i > 0) const Divider(height: 1),
          _RegisterRow(
            key: ValueKey('${_identity}_${student.studentId}'),
            name: student.fullName,
            mark: mark,
            billedByLesson: detail.billedByLesson,
            enabled: !_saving,
            onChanged: (next) => _set(student.studentId, next),
          ),
        ],
    ];
  }

  Widget? _actions(BuildContext context, LessonDetail detail, {required bool showRegister, required bool canMark}) {
    final t = AppLocalizations.of(context);
    final Widget row;
    if (showRegister) {
      row = Row(
        children: [
          if (_editing) ...[
            OutlinedButton(
              onPressed: _saving
                  ? null
                  : () => setState(() {
                        _editing = false;
                        _draft = Map.of(_initial);
                        _error = null;
                      }),
              child: Text(t.cancel),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: FilledButton(
              onPressed: _saving ? null : () => _save(detail),
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(t.saveAttendance),
            ),
          ),
        ],
      );
    } else if (detail.isTaken && canMark) {
      row = OutlinedButton.icon(
        onPressed: () => setState(() {
          _editing = true;
          _draft = Map.of(_initial);
        }),
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: Text(t.edit),
      );
    } else {
      return null;
    }
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant))),
        child: row,
      ),
    );
  }
}

/// A quiet note above the register: still to come, or moved.
class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// A student, the four marks as big buttons, and a reason for anyone who did
/// not come.
class _RegisterRow extends StatelessWidget {
  const _RegisterRow({
    super.key,
    required this.name,
    required this.mark,
    required this.billedByLesson,
    required this.enabled,
    required this.onChanged,
  });

  final String name;
  final _Mark mark;
  final bool billedByLesson;
  final bool enabled;
  final ValueChanged<_Mark> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final chosen = Tone.of(context, statusColor(mark.status));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(name, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600))),
              const SizedBox(width: 8),
              Text(statusLabel(t, mark.status), style: text.labelLarge?.copyWith(color: chosen.text)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final (i, status) in AttendanceStatus.values.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _StatusButton(
                    status: status,
                    selected: mark.status == status,
                    onTap: enabled
                        ? () => onChanged((status: status, reason: mark.reason, charged: defaultCharge(status)))
                        : null,
                  ),
                ),
              ],
            ],
          ),
          if (mark.status != AttendanceStatus.present) ...[
            const SizedBox(height: 8),
            TextFormField(
              initialValue: mark.reason,
              enabled: enabled,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: t.reasonPlaceholder,
                isDense: true,
                counterText: '',
              ),
              onChanged: (reason) => onChanged((status: mark.status, reason: reason, charged: mark.charged)),
            ),
          ],
          if (billedByLesson && mark.status.missed && mark.charged != null) ...[
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: ChargePill(charged: mark.charged!)),
          ],
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({required this.status, required this.selected, required this.onTap});

  final AttendanceStatus status;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final tone = Tone.of(context, statusColor(status));
    return Semantics(
      button: true,
      selected: selected,
      label: statusLabel(t, status),
      excludeSemantics: true,
      child: Tooltip(
        message: statusLabel(t, status),
        child: Material(
          color: selected ? tone.background : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: selected ? tone.border : scheme.outlineVariant, width: selected ? 1.5 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 44,
              child: Center(
                child: Text(
                  statusInitial(t, status),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: selected ? tone.text : scheme.onSurfaceVariant,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A taken register: how many came, who did not and why, and who took it.
class _Summary extends StatelessWidget {
  const _Summary({required this.detail});

  final LessonDetail detail;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final language = languageOf(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final marked = detail.students.where((s) => s.status != null).toList();
    final missing = marked.where((s) => s.status != AttendanceStatus.present).toList();
    final here = marked.length - missing.length;
    final late = marked.where((s) => s.status == AttendanceStatus.late).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.cameOf(here + late, marked.length), style: text.titleMedium),
        if (detail.recordedAt != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              [t.registerTaken, ?detail.recordedByName, formatDateTime(language, detail.recordedAt!)].join(' · '),
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        const SizedBox(height: 8),
        for (final student in missing) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(student.fullName),
            subtitle: (student.reason ?? '').isEmpty ? null : Text(student.reason!),
            trailing: Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (detail.billedByLesson && student.status!.missed)
                  ChargePill(charged: student.charged ?? student.status == AttendanceStatus.absent),
                Pill(statusLabel(t, student.status!), tone: Tone.of(context, statusColor(student.status!))),
              ],
            ),
          ),
          const Divider(height: 1),
        ],
        if (here > 0)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              missing.isEmpty ? t.everyone(here) : t.others(here),
              style: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
            ),
            trailing: Pill(statusLabel(t, AttendanceStatus.present), tone: Tone.of(context, green)),
          ),
      ],
    );
  }
}
