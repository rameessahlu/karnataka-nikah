import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/api.dart';
import '../../data/models.dart';
import '../browse.dart';
import '../common.dart';
import '../profile_view.dart';
import 'admin_profile.dart';

class AdminProfilesTab extends StatefulWidget {
  const AdminProfilesTab({super.key});
  @override
  State<AdminProfilesTab> createState() => _AdminProfilesTabState();
}

class _AdminProfilesTabState extends State<AdminProfilesTab> {
  String _q = '';
  String _status = 'active';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        child: TextField(
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.searchHint),
          onChanged: (v) => setState(() => _q = v),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(children: [
          for (final s in ['', ...profileStatuses])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                label: Text(s.isEmpty ? l.any : statusLabel(l, s)),
                selected: _status == s,
                onSelected: (_) => setState(() => _status = s),
              ),
            ),
        ]),
      ),
      Expanded(
        child: StreamBuilder<List<Profile>>(
          stream: Api.allProfiles(),
          builder: (c, snap) {
            if (snap.hasError) return Message(errorText(context, snap.error!));
            if (!snap.hasData) return const Busy();
            final list = snap.data!.where((p) => (_status.isEmpty || p.status == _status) && p.matches(_q)).toList();
            if (list.isEmpty) return Message(l.browseEmpty);
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
              itemCount: list.length,
              itemBuilder: (c, i) => ProfileCard(
                profile: list[i],
                trailing: Chip(label: Text(statusLabel(l, list[i].status))),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AdminProfileScreen(profileId: list[i].id)),
                ),
              ),
            );
          },
        ),
      ),
    ]);
  }
}

/// Accepted interests: the Rishta Coordinator shares contacts on WhatsApp and
/// collects the fee when it applies.
class AdminAcceptedTab extends StatefulWidget {
  const AdminAcceptedTab({super.key});
  @override
  State<AdminAcceptedTab> createState() => _AdminAcceptedTabState();
}

class _AdminAcceptedTabState extends State<AdminAcceptedTab> {
  bool _showHandled = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Column(children: [
      StreamBuilder<int>(
        stream: Api.pendingInterestCount(),
        builder: (c, snap) => ListTile(
          dense: true,
          title: Text(l.waitingCount(snap.data ?? 0)),
          trailing: FilterChip(
            label: Text(l.showHandled),
            selected: _showHandled,
            onSelected: (v) => setState(() => _showHandled = v),
          ),
        ),
      ),
      Expanded(
        child: StreamBuilder<List<Interest>>(
          stream: Api.acceptedInterests(),
          builder: (c, snap) {
            if (snap.hasError) return Message(errorText(context, snap.error!));
            if (!snap.hasData) return const Busy();
            final list = snap.data!.where((i) => _showHandled || !i.contactsShared).toList();
            if (list.isEmpty) return Message(l.noAccepted, icon: Icons.check_circle_outline);
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
              itemCount: list.length,
              itemBuilder: (c, i) => _AcceptedTile(interest: list[i]),
            );
          },
        ),
      ),
    ]);
  }
}

class _AcceptedTile extends StatelessWidget {
  const _AcceptedTile({required this.interest});
  final Interest interest;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final it = interest;
    final ref = Api.db.doc('interests/${it.id}');
    Widget family(String label, String code, String profileId) => FutureBuilder<Map<String, dynamic>>(
          future: Api.privateOf(profileId),
          builder: (c, snap) {
            final phone = snap.data?['phone'] as String? ?? '';
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('$label: $code'),
              subtitle: Text(phone),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AdminProfileScreen(profileId: profileId)),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.chat),
                tooltip: l.sendOnWhatsApp,
                onPressed: phone.isEmpty ? null : () => openWhatsApp(phone),
              ),
            );
          },
        );
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          family(l.interestsSent, it.fromCode, it.fromProfileId),
          family(l.interestsReceived, it.toCode, it.toProfileId),
          if (it.createdAt != null) Text(formatDate(context, it.createdAt!), style: Theme.of(context).textTheme.bodySmall),
          if (it.feeApplies)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: it.feePaid,
              title: Text('${l.feePaid} (₹${it.feeInr})'),
              onChanged: (v) => ref.update({'feePaid': v == true}),
            )
          else
            Text(l.noFee),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: it.contactsShared,
            title: Text(l.contactsShared),
            onChanged: (v) => ref.update({'contactsShared': v == true, 'handledAt': FieldValue.serverTimestamp()}),
          ),
        ]),
      ),
    );
  }
}

class AdminReportsTab extends StatelessWidget {
  const AdminReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final reasons = {
      'fake': l.reasonFake,
      'money': l.reasonMoney,
      'rude': l.reasonRude,
      'married': l.reasonMarried,
      'other': l.reasonOther,
    };
    return StreamBuilder<List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
      stream: Api.openReports(),
      builder: (c, snap) {
        if (snap.hasError) return Message(errorText(context, snap.error!));
        if (!snap.hasData) return const Busy();
        final list = snap.data!;
        if (list.isEmpty) return Message(l.noReports, icon: Icons.check_circle_outline);
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
          itemCount: list.length,
          itemBuilder: (c, i) {
            final r = list[i].data();
            final pid = r['profileId'] as String? ?? '';
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(reasons[r['reason']] ?? '${r['reason']}', style: Theme.of(context).textTheme.titleMedium),
                  if ((r['details'] as String? ?? '').isNotEmpty) Text(r['details'] as String),
                  const SizedBox(height: 8),
                  FutureBuilder<Profile?>(
                    future: Api.profile(pid),
                    builder: (c, s) => Text('${l.reportedBy}: ${s.data?.code ?? pid} ${s.data?.name ?? ''}'),
                  ),
                  OverflowBar(alignment: MainAxisAlignment.end, spacing: 8, children: [
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => AdminProfileScreen(profileId: pid)),
                      ),
                      child: Text(l.viewProfile),
                    ),
                    FilledButton(
                      onPressed: () => list[i].reference.update({'status': 'handled'}),
                      child: Text(l.markHandled),
                    ),
                  ]),
                ]),
              ),
            );
          },
        );
      },
    );
  }
}
