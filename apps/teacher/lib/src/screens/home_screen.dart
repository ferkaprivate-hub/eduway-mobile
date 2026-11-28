import 'package:eduway_core/eduway_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../state.dart';
import '../widgets.dart';

/// The teacher's start screen. Their lessons come next: a centre teacher's
/// "My lessons" and attendance, a school teacher's timetable, journal and marks.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final org = account.organization;
    final text = Theme.of(context).textTheme;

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
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(t.hello(account.fullName), style: text.headlineSmall),
            if (org != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(label: Text(org.isSchool ? t.privateSchool : t.courseCentre)),
              ),
            ],
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    const Icon(Icons.event_note_outlined, size: 32),
                    const SizedBox(width: 16),
                    Expanded(child: Text(t.lessonsSoon, style: text.bodyLarge)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
