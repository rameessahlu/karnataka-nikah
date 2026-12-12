import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/api.dart';
import '../data/models.dart';
import '../state/session.dart';
import 'account.dart';
import 'admin/admin_home.dart';
import 'browse.dart';
import 'common.dart';
import 'interests.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Session>();
    final l = context.l;
    // The Rishta Coordinator's own account has no family profile: show only her screens.
    if (!s.isMember) return const AdminHome();

    final pages = <Widget>[
      const BrowseScreen(),
      const InterestsScreen(),
      const AccountScreen(),
      if (s.isAdmin) const AdminHome(),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.people_outline), label: l.tabBrowse),
          NavigationDestination(
            icon: StreamBuilder<List<Interest>>(
              stream: Api.interestsReceived(s.uid),
              builder: (c, snap) {
                final waiting = (snap.data ?? []).where((i) => i.status == 'pending').length;
                return Badge(
                  isLabelVisible: waiting > 0,
                  label: Text('$waiting'),
                  child: const Icon(Icons.favorite_outline),
                );
              },
            ),
            label: l.tabInterests,
          ),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: l.tabAccount),
          if (s.isAdmin) NavigationDestination(icon: const Icon(Icons.verified_user_outlined), label: l.tabCoordinator),
        ],
      ),
    );
  }
}
