import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../brand.dart';
import '../../data/api.dart';
import '../../data/models.dart';
import '../common.dart';
import '../profile_view.dart';
import 'profile_form.dart';

/// One profile, as the Rishta Coordinator sees it: details, private phone numbers,
/// and the buttons to reset the password, change status or delete.
class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key, required this.profileId});
  final String profileId;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return StreamBuilder(
      stream: Api.db.doc('profiles/$profileId').snapshots(),
      builder: (context, snap) {
        if (snap.hasError) return Scaffold(appBar: AppBar(), body: Message(errorText(context, snap.error!)));
        if (!snap.hasData) return const Scaffold(body: Busy());
        if (!snap.data!.exists) return Scaffold(appBar: AppBar(), body: Message(l.errNotAvailable));
        final p = Profile.fromDoc(snap.data!);
        return Scaffold(
          appBar: AppBar(
            title: Text(p.code),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: l.editProfile,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileForm(existing: p))),
              ),
            ],
          ),
          body: ListView(padding: const EdgeInsets.all(20), children: [
            Chip(avatar: const Icon(Icons.flag, size: 18), label: Text(statusLabel(l, p.status))),
            const SizedBox(height: 8),
            ProfileDetails(profile: p),
            const Divider(height: 32),
            Text(l.privateSection, style: Theme.of(context).textTheme.titleMedium),
            FutureBuilder<Map<String, dynamic>>(
              future: Api.privateOf(p.id),
              builder: (c, s) {
                final d = s.data ?? {};
                String v(String k) => d[k] as String? ?? '';
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.username),
                    subtitle: Text(v('username')),
                  ),
                  for (final (label, key) in [(l.phone, 'phone'), (l.guardianPhone, 'guardianPhone')])
                    if (v(key).isNotEmpty)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(label),
                        subtitle: Text(v(key)),
                        trailing: IconButton(icon: const Icon(Icons.chat), onPressed: () => openWhatsApp(v(key))),
                      ),
                  for (final (label, key) in [
                    (l.guardianName, 'guardianName'),
                    (l.guardianRelation, 'guardianRelation'),
                    (l.idCheckNote, 'idCheckNote'),
                    (l.notes, 'notes'),
                  ])
                    if (v(key).isNotEmpty)
                      ListTile(contentPadding: EdgeInsets.zero, title: Text(label), subtitle: Text(v(key))),
                ]);
              },
            ),
            const Divider(height: 32),
            OutlinedButton.icon(
              icon: const Icon(Icons.key),
              label: Text(l.resetPassword),
              onPressed: () => _reset(context, p),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.flag),
              label: Text(l.changeStatus),
              onPressed: () => _status(context, p),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
              icon: const Icon(Icons.delete_forever),
              label: Text(l.deleteForever),
              onPressed: () => _delete(context, p),
            ),
          ]),
        );
      },
    );
  }

  Future<void> _reset(BuildContext context, Profile p) async {
    if (!await confirm(context, context.l.resetConfirm)) return;
    try {
      final r = await Api.call('resetPassword', {'profileId': p.id});
      final phone = (await Api.privateOf(p.id))['phone'] as String? ?? '';
      if (context.mounted) {
        await showLoginDialog(context, r['username'] as String, r['password'] as String, phone);
      }
    } catch (e) {
      if (context.mounted) toast(context, errorText(context, e));
    }
  }

  Future<void> _status(BuildContext context, Profile p) async {
    final l = context.l;
    var status = p.status;
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(l.changeStatus),
          content: SingleChildScrollView(
            child: RadioGroup<String>(
              groupValue: status,
              onChanged: (v) => setState(() => status = v ?? status),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(l.statusHelp),
                for (final s in profileStatuses)
                  RadioListTile<String>(value: s, title: Text(statusLabel(l, s)), contentPadding: EdgeInsets.zero),
                TextField(controller: note, decoration: InputDecoration(labelText: l.statusNote)),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.save)),
          ],
        ),
      ),
    );
    if (ok != true || status == p.status) return;
    try {
      await Api.call('setProfileStatus', {'profileId': p.id, 'status': status, 'note': note.text.trim()});
      if (context.mounted) toast(context, l.saved);
    } catch (e) {
      if (context.mounted) toast(context, errorText(context, e));
    }
  }

  Future<void> _delete(BuildContext context, Profile p) async {
    final l = context.l;
    if (!await confirm(context, l.deleteForeverConfirm, ok: l.deleteForever, danger: true)) return;
    try {
      await Api.call('deleteMember', {'profileId': p.id});
      if (context.mounted) Navigator.pop(context);
    } catch (e) {
      if (context.mounted) toast(context, errorText(context, e));
    }
  }
}

/// Shows a new login with buttons to copy it or send it on WhatsApp.
Future<void> showLoginDialog(BuildContext context, String username, String password, String phone) {
  final l = context.l;
  final lang = Localizations.localeOf(context).languageCode;
  final msg = l.loginMessage(Brand.i.nameFor(lang), username, password);
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (c) => AlertDialog(
      title: Text(l.loginCreatedTitle),
      content: SelectableText(msg),
      actions: [
        TextButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: msg));
            if (c.mounted) toast(c, l.copied);
          },
          child: Text(l.copy),
        ),
        if (phone.isNotEmpty)
          TextButton(onPressed: () => openWhatsApp(phone, msg), child: Text(l.sendOnWhatsApp)),
        FilledButton(onPressed: () => Navigator.pop(c), child: Text(l.continueButton)),
      ],
    ),
  );
}
