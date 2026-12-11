import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../brand.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../state/session.dart';
import 'common.dart';
import 'onboarding.dart';
import 'profile_view.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<Session>();
    final me = s.myProfile;
    return Scaffold(
      appBar: AppBar(title: Text(l.tabAccount), actions: const [LanguageButton()]),
      body: ListView(children: [
        if (me != null) ...[
          if (me.status != 'active')
            MaterialBanner(
              content: Text(l.myProfileHidden(statusLabel(l, me.status))),
              actions: [TextButton(onPressed: () => openSupport(), child: Text(l.contactUs))],
            ),
          ListTile(
            leading: const Icon(Icons.badge_outlined),
            title: Text(l.myProfile),
            subtitle: Text('${me.name} · ${me.code}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: Text(l.myProfile)),
                  body: ListView(padding: const EdgeInsets.all(20), children: [
                    ProfileDetails(profile: me),
                    const SizedBox(height: 16),
                    Text(l.editViaWhatsApp),
                  ]),
                ),
              ),
            ),
          ),
        ],
        StreamBuilder<AppConfig>(
          stream: Api.config(),
          builder: (c, snap) {
            final cfg = snap.data;
            if (cfg == null) return const SizedBox();
            final text = cfg.freeUntil != null && !cfg.feeNow
                ? l.pricingFree(formatDate(context, cfg.freeUntil!), cfg.connectFeeInr)
                : l.pricingFee(cfg.connectFeeInr);
            return ListTile(leading: const Icon(Icons.currency_rupee), title: Text(text));
          },
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.chat_outlined),
          title: Text(l.contactUs),
          onTap: () => openSupport(),
        ),
        ListTile(
          leading: const Icon(Icons.block),
          title: Text(l.blockedProfiles),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BlockedScreen())),
        ),
        ListTile(
          leading: const Icon(Icons.password),
          title: Text(l.changePassword),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SetPasswordScreen())),
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: Text(l.privacyPolicy),
          onTap: () => openUrl(Brand.i.privacyPolicyUrl),
        ),
        ListTile(
          leading: const Icon(Icons.description_outlined),
          title: Text(l.terms),
          onTap: () => openUrl(Brand.i.termsUrl),
        ),
        ListTile(leading: const Icon(Icons.logout), title: Text(l.logout), onTap: s.logOut),
        const Divider(),
        ListTile(
          key: const Key('deleteAccount'),
          leading: Icon(Icons.delete_forever, color: Theme.of(context).colorScheme.error),
          title: Text(l.deleteAccount, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          onTap: () => _delete(context),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final l = context.l;
    final s = context.read<Session>();
    final typed = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(l.deleteAccount),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(l.deleteConfirmBody),
            const SizedBox(height: 12),
            TextField(controller: typed, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l.deleteTypeHint)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error),
              onPressed: typed.text.trim().toUpperCase() == 'DELETE' ? () => Navigator.pop(c, true) : null,
              child: Text(l.deleteAccount),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await s.deleteMyAccount();
      messenger.showSnackBar(SnackBar(content: Text(l.deleteDone)));
    } catch (e) {
      if (context.mounted) toast(context, errorText(context, e));
    }
  }
}

class BlockedScreen extends StatelessWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<Session>();
    final ids = s.blocked;
    return Scaffold(
      appBar: AppBar(title: Text(l.blockedProfiles)),
      body: ids.isEmpty
          ? Message(l.noBlocked)
          : ListView(children: [
              for (final id in ids)
                FutureBuilder<Profile?>(
                  future: Api.profile(id),
                  builder: (c, snap) => ListTile(
                    title: Text(snap.data?.name ?? '…'),
                    subtitle: Text(snap.data?.code ?? ''),
                    trailing: TextButton(
                      onPressed: () => Api.setBlocked(s.uid, ids.where((x) => x != id).toList()),
                      child: Text(l.unblock),
                    ),
                  ),
                ),
            ]),
    );
  }
}
