import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../brand.dart';
import '../state/session.dart';
import 'common.dart';

/// First login (or "Change password" later): the family picks its own password.
class SetPasswordScreen extends StatefulWidget {
  const SetPasswordScreen({super.key, this.firstTime = false});
  final bool firstTime;
  @override
  State<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends State<SetPasswordScreen> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    final l = context.l;
    if (_a.text.length < 8) return setState(() => _error = l.passwordTooShort);
    if (_a.text != _b.text) return setState(() => _error = l.passwordsDontMatch);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<Session>().setOwnPassword(_a.text);
      if (!mounted) return;
      if (!widget.firstTime) {
        toast(context, l.saved);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.setPasswordTitle),
        actions: [
          const LanguageButton(),
          if (widget.firstTime)
            IconButton(icon: const Icon(Icons.logout), tooltip: l.logout, onPressed: context.read<Session>().logOut),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        Text(l.setPasswordBody),
        const SizedBox(height: 20),
        TextField(
          controller: _a,
          obscureText: true,
          autofillHints: const [AutofillHints.newPassword],
          decoration: InputDecoration(labelText: l.newPassword),
        ),
        const SizedBox(height: 12),
        TextField(controller: _b, obscureText: true, decoration: InputDecoration(labelText: l.confirmPassword)),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        const SizedBox(height: 20),
        FilledButton(onPressed: _busy ? null : _save, child: Text(l.save)),
      ]),
    );
  }
}

/// Shown once: house rules, 18+ and consent to the privacy policy.
class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key});
  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  bool _age = false;
  bool _agree = false;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.termsTitle), actions: const [LanguageButton()]),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        Text(l.termsBody, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6)),
        const SizedBox(height: 16),
        CheckboxListTile(
          key: const Key('age'),
          value: _age,
          onChanged: (v) => setState(() => _age = v ?? false),
          title: Text(l.termsAge),
          controlAffinity: ListTileControlAffinity.leading,
        ),
        CheckboxListTile(
          key: const Key('agree'),
          value: _agree,
          onChanged: (v) => setState(() => _agree = v ?? false),
          title: Text(l.termsAgree),
          controlAffinity: ListTileControlAffinity.leading,
        ),
        Wrap(spacing: 8, children: [
          TextButton(onPressed: () => openUrl(Brand.i.privacyPolicyUrl), child: Text(l.privacyPolicy)),
          TextButton(onPressed: () => openUrl(Brand.i.termsUrl), child: Text(l.terms)),
        ]),
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('termsContinue'),
          onPressed: _age && _agree && !_busy
              ? () async {
                  setState(() => _busy = true);
                  try {
                    await context.read<Session>().acceptTerms();
                  } catch (e) {
                    if (context.mounted) toast(context, errorText(context, e));
                  } finally {
                    if (mounted) setState(() => _busy = false);
                  }
                }
              : null,
          child: Text(l.continueButton),
        ),
      ]),
    );
  }
}
