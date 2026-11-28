import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../state.dart';
import '../widgets.dart';

/// A teacher's sign-in starts with a password someone else made; the app asks
/// for their own before anything else. The server's own rules (not one
/// repeated character, not 1234567890, not their phone) answer from the
/// server, in their language.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _given = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _given.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit(String? remembered) async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).changePassword(current: remembered ?? _given.text, next: _next.text);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    // Typed a moment ago at sign-in; asked again only after a restart.
    final remembered = ref.read(sessionProvider.notifier).givenPassword;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.newPasswordTitle),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.newPasswordBody, style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 24),
                if (remembered == null) ...[
                  PasswordField(
                    controller: _given,
                    label: t.givenPassword,
                    textInputAction: TextInputAction.next,
                    validator: (v) => (v == null || v.isEmpty) ? t.required : null,
                  ),
                  const SizedBox(height: 12),
                ],
                PasswordField(
                  controller: _next,
                  label: t.newPassword,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || v.length < 10) ? t.passwordTooShort : null,
                ),
                const SizedBox(height: 12),
                PasswordField(
                  controller: _repeat,
                  label: t.repeatPassword,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(remembered),
                  validator: (v) => v != _next.text ? t.passwordsDiffer : null,
                ),
                if (_error != null) ...[const SizedBox(height: 16), ErrorLine(_error!)],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : () => _submit(remembered),
                  child: _busy
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(t.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
