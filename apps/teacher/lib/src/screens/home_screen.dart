import 'package:eduway_core/eduway_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../lessons_ui.dart';
import '../state.dart';
import '../widgets.dart';
import 'group_screen.dart';
import 'lesson_screen.dart';

/// The teacher's start screen. At a course centre: today's lessons, with the
/// way in to each register, and the groups they teach. A private school's
/// timetable, journal and marks come next.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final org = account.organization;

    return Scaffold(
      appBar: AppBar(
        title: Text(org?.name ?? t.appTitle),
        actions: [
          const LanguageMenu(),
          IconButton(
            tooltip: t.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(sessionProvider.notifier).signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: org?.isSchool == true ? _SchoolSoon(account: account) : _CentreDay(account: account),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final org = account.organization;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.hello(account.fullName), style: Theme.of(context).textTheme.headlineSmall),
        if (org != null) ...[
          const SizedBox(height: 8),
          Chip(label: Text(org.isSchool ? t.privateSchool : t.courseCentre)),
        ],
      ],
    );
  }
}

/// Until the school screens exist.
class _SchoolSoon extends StatelessWidget {
  const _SchoolSoon({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Greeting(account: account),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                const Icon(Icons.event_note_outlined, size: 32),
                const SizedBox(width: 16),
                Expanded(child: Text(t.lessonsSoon, style: Theme.of(context).textTheme.bodyLarge)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A course centre teacher's day, as the website's *My lessons*.
class _CentreDay extends ConsumerWidget {
  const _CentreDay({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(myLessonsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        try {
          ref.invalidate(myLessonsProvider);
          await ref.read(myLessonsProvider.future);
        } catch (_) {
          // Shown on the screen by the provider's own error.
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _Greeting(account: account),
          const SizedBox(height: 8),
          ...home.when(
            data: (day) => _day(context, day),
            loading: () => const [
              Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator())),
            ],
            error: (error, _) => [LoadFailed(error: error, onRetry: () => ref.invalidate(myLessonsProvider))],
          ),
        ],
      ),
    );
  }

  List<Widget> _day(BuildContext context, MyLessons day) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language = languageOf(context);

    if (day.groups.isEmpty) {
      return [EmptyMessage(icon: Icons.menu_book_outlined, title: t.noGroupsTitle, body: t.noGroupsBody)];
    }

    final canMark = account.can(const ['myLessons.attendance', 'groups.attendance']);
    return [
      const SizedBox(height: 8),
      Text('${t.today}, ${formatDayMonth(language, day.today)}', style: text.titleMedium),
      const SizedBox(height: 8),
      if (day.lessons.isEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(t.noneToday, style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
        ),
      for (final lesson in day.lessons) _TodayLesson(lesson: lesson, canMark: canMark),
      const SizedBox(height: 24),
      Text(t.myGroups, style: text.titleMedium),
      const SizedBox(height: 8),
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final (i, group) in day.groups.indexed) ...[
              if (i > 0) const Divider(height: 1),
              ListTile(
                title: Text(group.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(t.studentCount(group.studentCount)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => GroupScreen(courseId: group.id, name: group.name)),
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }
}

/// One of today's lessons: what and where, whether the register is taken,
/// and the way in to it.
class _TodayLesson extends StatelessWidget {
  const _TodayLesson({required this.lesson, required this.canMark});

  final MyLesson lesson;
  final bool canMark;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final taken = lesson.state == LessonState.taken;
    void open() => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LessonScreen(lessonKey: lesson.key)));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ColorDot(scheduleColor(lesson.color)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      lesson.courseName,
                      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                ['${lesson.startTime}–${lesson.endTime}', ?lesson.roomName].join(' · '),
                style: text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Pill(
                    taken ? t.registerTaken : t.notTaken,
                    tone: taken ? Tone.of(context, green) : Tone.neutral(context),
                  ),
                  const Spacer(),
                  if (canMark)
                    taken
                        ? OutlinedButton.icon(onPressed: open, icon: const Icon(Icons.check, size: 18), label: Text(t.attendance))
                        : FilledButton.icon(
                            onPressed: open,
                            icon: const Icon(Icons.check, size: 18),
                            label: Text(t.takeAttendance),
                          ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
