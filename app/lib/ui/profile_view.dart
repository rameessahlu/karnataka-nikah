import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/api.dart';
import '../data/models.dart';
import '../state/session.dart';
import 'common.dart';

/// All details of one profile. No photos and no phone numbers, ever.
class ProfileDetails extends StatelessWidget {
  const ProfileDetails({super.key, required this.profile});
  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = profile;
    final rows = <(String, String)>[
      (l.fieldCode, p.code),
      (l.fieldGender, genderLabel(l, p.gender)),
      if (p.age != null) (l.fieldAge, l.yearsOld(p.age!)),
      if (p.heightCm != null) (l.fieldHeight, l.heightCm(p.heightCm!)),
      (l.fieldMaritalStatus, maritalLabel(l, p.maritalStatus)),
      (l.fieldSect, p.sect),
      (l.fieldCommunity, p.community),
      (l.fieldMotherTongue, p.motherTongue),
      (l.fieldEducation, p.education),
      (l.fieldOccupation, p.occupation),
      (l.fieldIncome, p.income),
      (l.fieldCity, p.city),
      (l.fieldDistrict, p.district),
      (l.fieldReligious, p.religiousPractice),
      (l.fieldFamily, p.familyDetails),
      (l.fieldAbout, p.about),
      (l.fieldPartner, p.partnerPreferences),
    ].where((r) => r.$2.isNotEmpty).toList();
    final t = Theme.of(context).textTheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        CircleAvatar(radius: 32, child: Text(p.name.isEmpty ? '?' : p.name.characters.first.toUpperCase(), style: t.headlineSmall)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, style: t.headlineSmall),
            Row(children: [
              Icon(Icons.verified, size: 18, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 4),
              Flexible(child: Text(l.verifiedBadge, style: t.labelLarge)),
            ]),
          ]),
        ),
      ]),
      const SizedBox(height: 16),
      for (final r in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.$1, style: t.labelMedium?.copyWith(color: Theme.of(context).colorScheme.outline)),
            Text(r.$2, style: t.bodyLarge),
          ]),
        ),
    ]);
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.profile});
  final Profile profile;
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Interest? _mine; // I sent to them
  Interest? _theirs; // they sent to me
  bool _loaded = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadInterests();
  }

  Future<Interest?> _get(String id) async {
    try {
      final d = await Api.db.doc('interests/$id').get();
      return d.exists ? Interest.fromDoc(d) : null;
    } on FirebaseException {
      return null; // not there (rules refuse reads of missing docs)
    }
  }

  Future<void> _loadInterests() async {
    final me = context.read<Session>().myProfile?.id;
    if (me == null) return setState(() => _loaded = true);
    final them = widget.profile.id;
    final r = await Future.wait([_get('${me}_$them'), _get('${them}_$me')]);
    if (mounted) {
      setState(() {
        _mine = r[0];
        _theirs = r[1];
        _loaded = true;
      });
    }
  }

  Future<void> _send(AppConfig cfg) async {
    final l = context.l;
    final text = cfg.feeNow ? l.interestConfirmFee(cfg.connectFeeInr) : l.interestConfirmFree;
    if (!await confirm(context, '${l.interestConfirmTitle}\n\n$text', ok: l.send)) return;
    setState(() => _busy = true);
    try {
      final res = await Api.sendInterest(widget.profile.id);
      if (!mounted) return;
      toast(context, l.interestSentLeft((res['left'] as num?)?.toInt() ?? 0));
      await _loadInterests();
    } catch (e) {
      if (mounted) toast(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _report() async {
    final sent = await showDialog<bool>(context: context, builder: (_) => ReportDialog(profile: widget.profile));
    if (sent == true && mounted) toast(context, context.l.reportSent);
  }

  Future<void> _block() async {
    final s = context.read<Session>();
    if (!await confirm(context, context.l.blockConfirm, ok: context.l.block, danger: true)) return;
    try {
      await Api.setBlocked(s.uid, {...s.blocked, widget.profile.id}.toList());
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) toast(context, errorText(context, e));
    }
  }

  Widget _action(AppConfig cfg) {
    final l = context.l;
    if (!_loaded) return const Busy();
    if (_theirs != null && _theirs!.status == 'pending') {
      return Text(l.errTheySentYou, textAlign: TextAlign.center);
    }
    if (_mine != null) {
      final label = switch (_mine!.status) {
        'accepted' => l.statusAccepted,
        'declined' => l.statusNotAvailable,
        _ => l.statusWaiting,
      };
      return OutlinedButton.icon(onPressed: null, icon: const Icon(Icons.check), label: Text('${l.interestAlreadySent} · $label'));
    }
    if (_theirs != null && _theirs!.status == 'accepted') {
      return Text(l.acceptedNextStep, textAlign: TextAlign.center);
    }
    return FilledButton.icon(
      key: const Key('sendInterest'),
      onPressed: _busy ? null : () => _send(cfg),
      icon: const Icon(Icons.favorite),
      label: Padding(padding: const EdgeInsets.all(10), child: Text(l.sendInterest)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<Session>();
    final isMine = widget.profile.ownerUid == s.uid;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.profile.code),
        actions: [
          if (!isMine && s.isMember)
            PopupMenuButton<String>(
              onSelected: (v) => v == 'report' ? _report() : _block(),
              itemBuilder: (c) => [
                PopupMenuItem(value: 'report', child: Text(l.report)),
                PopupMenuItem(value: 'block', child: Text(l.block)),
              ],
            ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        ProfileDetails(profile: widget.profile),
        const SizedBox(height: 16),
        Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              const Icon(Icons.lock_outline),
              const SizedBox(width: 12),
              Expanded(child: Text(l.noPhotosNote)),
            ]),
          ),
        ),
        const SizedBox(height: 80),
      ]),
      bottomNavigationBar: isMine || !s.isMember
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: StreamBuilder<AppConfig>(
                  stream: Api.config(),
                  builder: (c, snap) => _action(snap.data ?? AppConfig({})),
                ),
              ),
            ),
    );
  }
}

class ReportDialog extends StatefulWidget {
  const ReportDialog({super.key, required this.profile});
  final Profile profile;
  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  String _reason = 'fake';
  final _details = TextEditingController();
  bool _busy = false;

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
    return AlertDialog(
      title: Text(l.reportTitle),
      content: SingleChildScrollView(
        child: RadioGroup<String>(
          groupValue: _reason,
          onChanged: (v) => setState(() => _reason = v ?? 'other'),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final e in reasons.entries)
              RadioListTile<String>(value: e.key, title: Text(e.value), contentPadding: EdgeInsets.zero),
            TextField(
              controller: _details,
              maxLines: 3,
              maxLength: 1000,
              decoration: InputDecoration(labelText: l.reportDetails),
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(
          onPressed: _busy
              ? null
              : () async {
                  setState(() => _busy = true);
                  try {
                    await Api.report(context.read<Session>().uid, widget.profile.id, _reason, _details.text.trim());
                    if (context.mounted) Navigator.pop(context, true);
                  } catch (e) {
                    if (context.mounted) toast(context, errorText(context, e));
                    if (mounted) setState(() => _busy = false);
                  }
                },
          child: Text(l.send),
        ),
      ],
    );
  }
}

String formatDate(BuildContext context, DateTime d) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(d.toLocal());
