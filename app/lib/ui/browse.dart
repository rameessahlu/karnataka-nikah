import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/api.dart';
import '../data/models.dart';
import '../state/session.dart';
import 'common.dart';
import 'profile_view.dart';

/// List of active profiles of the other gender, newest first, with filters.
class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});
  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final List<Profile> _all = [];
  DocumentSnapshot? _cursor;
  bool _done = false;
  bool _loading = false;
  Object? _error;
  final _filters = BrowseFilters();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _reload() async {
    setState(() {
      _all.clear();
      _cursor = null;
      _done = false;
      _error = null;
    });
    await _more();
  }

  /// Loads pages until at least one page of matches is shown, or all are loaded.
  Future<void> _more() async {
    if (_loading || _done) return;
    final s = context.read<Session>();
    setState(() => _loading = true);
    try {
      final before = _visible(s).length;
      do {
        final (page, next) = await Api.browsePage(gender: s.oppositeGender, after: _cursor);
        _all.addAll(page);
        _cursor = next;
        _done = next == null;
      } while (!_done && _visible(s).length - before < Api.pageSize);
    } catch (e) {
      _error = e;
    }
    if (mounted) setState(() => _loading = false);
  }

  List<Profile> _visible(Session s) {
    final blocked = s.blocked.toSet();
    return _all.where((p) => !blocked.contains(p.id) && _filters.matches(p)).toList();
  }

  Future<void> _openFilters() async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (c) => FilterSheet(filters: _filters),
    );
    if (changed == true) {
      setState(() {});
      if (!_done) _more();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Session>();
    final l = context.l;
    final list = _visible(s);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabBrowse),
        actions: [
          IconButton(
            icon: Badge(isLabelVisible: !_filters.isEmpty, child: const Icon(Icons.tune)),
            tooltip: l.filters,
            onPressed: _openFilters,
          ),
          const LanguageButton(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: Builder(builder: (context) {
          if (_error != null && list.isEmpty) {
            return Message(errorText(context, _error!),
                action: OutlinedButton(onPressed: _reload, child: Text(l.retry)));
          }
          if (list.isEmpty && _loading) return const Busy();
          if (list.isEmpty) return ListView(children: [const SizedBox(height: 80), Message(l.browseEmpty)]);
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length + 1,
            itemBuilder: (c, i) {
              if (i == list.length) {
                if (_done) return const SizedBox(height: 24);
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: _loading
                      ? const Busy()
                      : OutlinedButton(onPressed: _more, child: Text(l.loadMore)),
                );
              }
              return ProfileCard(
                profile: list[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfileScreen(profile: list[i])),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}

class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key, required this.profile, this.onTap, this.trailing});
  final Profile profile;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = profile;
    final t = Theme.of(context).textTheme;
    final line2 = [
      if (p.age != null) l.yearsOld(p.age!),
      if (p.city.isNotEmpty) p.city,
      if (p.maritalStatus.isNotEmpty && p.maritalStatus != 'never_married') maritalLabel(l, p.maritalStatus),
    ].join(' · ');
    final line3 = [p.education, p.occupation].where((x) => x.isNotEmpty).join(' · ');
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(
              radius: 26,
              child: Text(p.name.isEmpty ? '?' : p.name.characters.first.toUpperCase(), style: t.titleLarge),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(p.name, style: t.titleMedium, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  Text(p.code, style: t.labelMedium?.copyWith(color: Theme.of(context).colorScheme.outline)),
                ]),
                if (line2.isNotEmpty) Text(line2),
                if (line3.isNotEmpty) Text(line3, maxLines: 2, overflow: TextOverflow.ellipsis, style: t.bodySmall),
                if (p.community.isNotEmpty || p.sect.isNotEmpty)
                  Text([p.sect, p.community].where((x) => x.isNotEmpty).join(' · '), style: t.bodySmall),
              ]),
            ),
            ?trailing,
          ]),
        ),
      ),
    );
  }
}

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.filters});
  final BrowseFilters filters;
  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late final _from = TextEditingController(text: widget.filters.ageFrom?.toString() ?? '');
  late final _to = TextEditingController(text: widget.filters.ageTo?.toString() ?? '');
  late final _city = TextEditingController(text: widget.filters.city);
  late final _community = TextEditingController(text: widget.filters.community);
  late final _education = TextEditingController(text: widget.filters.education);
  late String _marital = widget.filters.maritalStatus;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.filters, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _from,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.ageFrom),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _to,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.ageTo),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          TextField(controller: _city, decoration: InputDecoration(labelText: l.fieldCity)),
          const SizedBox(height: 12),
          TextField(controller: _community, decoration: InputDecoration(labelText: '${l.fieldCommunity} / ${l.fieldSect}')),
          const SizedBox(height: 12),
          TextField(controller: _education, decoration: InputDecoration(labelText: l.educationContains)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _marital,
            decoration: InputDecoration(labelText: l.maritalStatus),
            items: [
              DropdownMenuItem(value: '', child: Text(l.any)),
              for (final m in maritalStatuses) DropdownMenuItem(value: m, child: Text(maritalLabel(l, m))),
            ],
            onChanged: (v) => setState(() => _marital = v ?? ''),
          ),
          const SizedBox(height: 20),
          Row(children: [
            TextButton(
              onPressed: () {
                final f = widget.filters;
                f.ageFrom = f.ageTo = null;
                f.city = f.community = f.education = f.maritalStatus = '';
                Navigator.pop(context, true);
              },
              child: Text(l.clearFilters),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () {
                final f = widget.filters;
                f.ageFrom = int.tryParse(_from.text);
                f.ageTo = int.tryParse(_to.text);
                f.city = _city.text.trim();
                f.community = _community.text.trim();
                f.education = _education.text.trim();
                f.maritalStatus = _marital;
                Navigator.pop(context, true);
              },
              child: Text(l.apply),
            ),
          ]),
        ]),
      ),
    );
  }
}
