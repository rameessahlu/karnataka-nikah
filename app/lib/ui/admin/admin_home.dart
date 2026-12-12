import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/api.dart';
import '../../state/session.dart';
import '../common.dart';
import 'admin_lists.dart';
import 'admin_settings.dart';
import 'profile_form.dart';

/// The Rishta Coordinator's screens: profiles, accepted interests, reports, settings.
class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = context.watch<Session>();
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.tabCoordinator),
          actions: [
            const LanguageButton(),
            if (!s.isMember) IconButton(icon: const Icon(Icons.logout), tooltip: l.logout, onPressed: s.logOut),
          ],
          bottom: TabBar(isScrollable: true, tabs: [
            Tab(text: l.adminProfiles),
            Tab(
              child: StreamBuilder(
                stream: Api.acceptedInterests(),
                builder: (c, snap) {
                  final n = (snap.data ?? []).where((i) => !i.contactsShared).length;
                  return Badge(isLabelVisible: n > 0, label: Text('$n'), child: Text(l.adminAccepted));
                },
              ),
            ),
            Tab(
              child: StreamBuilder(
                stream: Api.openReports(),
                builder: (c, snap) {
                  final n = snap.data?.length ?? 0;
                  return Badge(isLabelVisible: n > 0, label: Text('$n'), child: Text(l.adminReports));
                },
              ),
            ),
            Tab(text: l.adminSettings),
          ]),
        ),
        body: const TabBarView(children: [
          AdminProfilesTab(),
          AdminAcceptedTab(),
          AdminReportsTab(),
          AdminSettingsTab(),
        ]),
        floatingActionButton: Builder(
          builder: (c) => FloatingActionButton.extended(
            key: const Key('addProfile'),
            icon: const Icon(Icons.person_add),
            label: Text(l.addProfile),
            onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => const ProfileForm())),
          ),
        ),
      ),
    );
  }
}
