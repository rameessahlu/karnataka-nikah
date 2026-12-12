import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'brand.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'state/locale.dart';
import 'state/session.dart';
import 'ui/common.dart';
import 'ui/gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Brand.load();
  final locale = LocaleController();
  await locale.load();

  final options = DefaultFirebaseOptions.currentPlatform;
  if (options == null) {
    runApp(NikahApp(locale: locale, configured: false));
    return;
  }
  await Firebase.initializeApp(options: options);
  if (DefaultFirebaseOptions.useEmulator) {
    final host = defaultTargetPlatform == TargetPlatform.android && !kIsWeb ? '10.0.2.2' : 'localhost';
    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
    FirebaseFunctions.instanceFor(region: 'asia-south1').useFunctionsEmulator(host, 5001);
  }
  runApp(NikahApp(locale: locale, configured: true));
}

class NikahApp extends StatelessWidget {
  const NikahApp({super.key, required this.locale, required this.configured});
  final LocaleController locale;
  final bool configured;

  static ThemeData theme() {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF1B6B4F));
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      // Bigger text: many parents will use this.
      textTheme: Typography.material2021().black.apply(fontSizeFactor: 1.08),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Session sits above MaterialApp so every screen (and pushed page) can reach it.
    final app = ChangeNotifierProvider.value(
      value: locale,
      child: Consumer<LocaleController>(
        builder: (context, lc, _) => MaterialApp(
          onGenerateTitle: (c) => Brand.i.nameFor(Localizations.localeOf(c).languageCode),
          debugShowCheckedModeBanner: false,
          theme: theme(),
          locale: lc.locale,
          supportedLocales: L.supportedLocales,
          localizationsDelegates: const [
            L.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: configured ? const Gate() : Builder(builder: (c) => Scaffold(body: Message(c.l.notConfigured))),
        ),
      ),
    );
    return configured ? ChangeNotifierProvider(create: (_) => Session(), child: app) : app;
  }
}
