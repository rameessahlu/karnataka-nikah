import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/session.dart';
import 'common.dart';
import 'home.dart';
import 'login.dart';
import 'onboarding.dart';

/// Shows the right screen for where the family is: login, first password,
/// terms, or the app.
class Gate extends StatelessWidget {
  const Gate({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<Session>();
    return switch (s.state) {
      SessionState.loading => const Scaffold(body: Busy()),
      SessionState.signedOut => const LoginScreen(),
      SessionState.noAccount => Scaffold(
          body: Message(
            context.l.noAccount,
            action: Column(children: [
              FilledButton(onPressed: () => openSupport(), child: Text(context.l.contactUs)),
              TextButton(onPressed: s.logOut, child: Text(context.l.logout)),
            ]),
          ),
        ),
      SessionState.needsPassword => const SetPasswordScreen(firstTime: true),
      SessionState.needsTerms => const TermsScreen(),
      SessionState.ready => const HomeScreen(),
    };
  }
}
