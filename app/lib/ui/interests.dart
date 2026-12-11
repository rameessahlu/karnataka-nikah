import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/api.dart';
import '../data/models.dart';
import '../state/session.dart';
import 'browse.dart';
import 'common.dart';
import 'profile_view.dart';

class InterestsScreen extends StatelessWidget {
  const InterestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final uid = context.watch<Session>().uid;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.tabInterests),
          actions: const [LanguageButton()],
          bottom: TabBar(tabs: [Tab(text: l.interestsReceived), Tab(text: l.interestsSent)]),
        ),
        body: TabBarView(children: [
          _List(stream: Api.interestsReceived(uid), received: true, empty: l.noInterestsReceived),
          _List(stream: Api.interestsSent(uid), received: false, empty: l.noInterestsSent),
        ]),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.stream, required this.received, required this.empty});
  final Stream<List<Interest>> stream;
  final bool received;
  final String empty;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Interest>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.hasError) return Message(errorText(context, snap.error!));
        if (!snap.hasData) return const Busy();
        final items = snap.data!;
        if (items.isEmpty) return Message(empty, icon: Icons.favorite_outline);
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: items.length,
          itemBuilder: (c, i) => InterestTile(interest: items[i], received: received),
        );
      },
    );
  }
}

class InterestTile extends StatefulWidget {
  const InterestTile({super.key, required this.interest, required this.received});
  final Interest interest;
  final bool received;
  @override
  State<InterestTile> createState() => _InterestTileState();
}

class _InterestTileState extends State<InterestTile> {
  late final Future<Profile?> _other =
      Api.profile(widget.received ? widget.interest.fromProfileId : widget.interest.toProfileId);
  bool _busy = false;

  Future<void> _run(Future<void> Function() f, String question) async {
    if (!await confirm(context, question)) return;
    setState(() => _busy = true);
    try {
      await f();
    } catch (e) {
      if (mounted) toast(context, errorText(context, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final it = widget.interest;
    final t = Theme.of(context).textTheme;
    return FutureBuilder<Profile?>(
      future: _other,
      builder: (context, snap) {
        final other = snap.data;
        final code = widget.received ? it.fromCode : it.toCode;
        Widget status;
        final actions = <Widget>[];
        switch (it.status) {
          case 'pending':
            if (widget.received) {
              status = Text(l.statusWaiting, style: t.labelLarge);
              actions
                ..add(TextButton(
                  onPressed: _busy ? null : () => _run(() => Api.respondInterest(it.id, false), l.declineConfirm),
                  child: Text(l.decline),
                ))
                ..add(FilledButton(
                  onPressed: _busy ? null : () => _run(() => Api.respondInterest(it.id, true), l.acceptConfirm),
                  child: Text(l.accept),
                ));
            } else {
              status = Text(l.statusWaiting, style: t.labelLarge);
              actions.add(TextButton(
                onPressed: _busy ? null : () => _run(() => Api.cancelInterest(it.id), '${l.withdraw}?'),
                child: Text(l.withdraw),
              ));
            }
          case 'accepted':
            status = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.statusAccepted, style: t.labelLarge?.copyWith(color: Theme.of(context).colorScheme.primary)),
              Text(l.acceptedNextStep),
              if (!widget.received) Text(it.feeApplies && !it.feePaid ? l.feeDue(it.feeInr) : l.feeNotDue),
            ]);
          default:
            // A decline is shown gently to the sender.
            status = Text(widget.received ? l.statusDeclinedByYou : l.statusNotAvailable, style: t.labelLarge);
        }
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (other != null)
                ProfileCard(
                  profile: other,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(profile: other))),
                )
              else
                ListTile(title: Text(code), subtitle: snap.connectionState == ConnectionState.done ? Text(l.statusNotAvailable) : null),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: status),
              if (actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: OverflowBar(alignment: MainAxisAlignment.end, spacing: 8, children: actions),
                ),
            ]),
          ),
        );
      },
    );
  }
}
