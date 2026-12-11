import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../brand.dart';
import '../l10n/app_localizations.dart';
import '../state/locale.dart';

extension LX on BuildContext {
  L get l => L.of(this);
}

Future<void> openUrl(String url) async {
  if (url.isEmpty) return;
  await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
}

/// Opens WhatsApp to [number] (digits with country code, e.g. 9198xxxxxxx).
Future<void> openWhatsApp(String number, [String text = '']) async {
  final digits = number.replaceAll(RegExp(r'[^0-9]'), '');
  final withCountry = digits.length == 10 ? '91$digits' : digits;
  final q = text.isEmpty ? '' : '?text=${Uri.encodeComponent(text)}';
  await openUrl('https://wa.me/$withCountry$q');
}

Future<void> openSupport([String text = '']) => openWhatsApp(Brand.i.supportWhatsApp, text);

/// Turns an error into a sentence the family can understand.
String errorText(BuildContext context, Object e) {
  final l = context.l;
  if (e is FirebaseFunctionsException) {
    switch (e.message) {
      case 'daily-limit':
        return l.errDailyLimit;
      case 'already-sent':
        return l.errAlreadySent;
      case 'not-available':
        return l.errNotAvailable;
      case 'they-sent-you-one':
        return l.errTheySentYou;
      case 'your-profile-not-active':
        return l.errYourProfileNotActive;
    }
    if (e.code == 'invalid-argument' || e.code == 'already-exists' || e.code == 'failed-precondition') {
      return e.message ?? l.errGeneric;
    }
  }
  if (e is FirebaseAuthException) {
    if (e.code == 'user-disabled') return l.loginDisabled;
    if (e.code == 'requires-recent-login') return l.loginAgain;
    if (['wrong-password', 'user-not-found', 'invalid-credential', 'invalid-email', 'invalid-login-credentials']
        .contains(e.code)) {
      return l.loginFailed;
    }
  }
  return l.errGeneric;
}

void toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

Future<bool> confirm(BuildContext context, String text, {String? ok, bool danger = false}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      content: Text(text),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.l.cancel)),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error) : null,
          onPressed: () => Navigator.pop(c, true),
          child: Text(ok ?? c.l.continueButton),
        ),
      ],
    ),
  );
  return res == true;
}

String genderLabel(L l, String g) => g == 'male' ? l.male : g == 'female' ? l.female : g;

String maritalLabel(L l, String m) => switch (m) {
      'never_married' => l.neverMarried,
      'divorced' => l.divorced,
      'widowed' => l.widowed,
      _ => m,
    };

String statusLabel(L l, String s) => switch (s) {
      'active' => l.statusActive,
      'engaged' => l.statusEngaged,
      'on_hold' => l.statusOnHold,
      'married' => l.statusMarried,
      'removed' => l.statusRemoved,
      _ => s,
    };

const profileStatuses = ['active', 'engaged', 'on_hold', 'married', 'removed'];
const maritalStatuses = ['never_married', 'divorced', 'widowed'];

/// English / اردو switch.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final lc = context.read<LocaleController>();
    final isUr = Localizations.localeOf(context).languageCode == 'ur';
    return TextButton.icon(
      icon: const Icon(Icons.translate),
      label: Text(isUr ? context.l.english : context.l.urdu),
      onPressed: () => lc.set(isUr ? 'en' : 'ur'),
    );
  }
}

class Busy extends StatelessWidget {
  const Busy({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

class Message extends StatelessWidget {
  const Message(this.text, {super.key, this.icon = Icons.info_outline, this.action});
  final String text;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ]),
        ),
      );
}
