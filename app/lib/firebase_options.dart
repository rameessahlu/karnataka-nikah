// Placeholder. Run `flutterfire configure` in the app folder to replace this
// file with your Firebase project's settings (see app/README.md).
//
// For local testing against the Firebase emulators, run with
// --dart-define=USE_EMULATOR=true and the demo settings below are used.
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static const bool useEmulator = bool.fromEnvironment('USE_EMULATOR');

  /// Null until `flutterfire configure` has been run.
  static FirebaseOptions? get currentPlatform {
    if (useEmulator) return demo;
    return null;
  }

  static const FirebaseOptions demo = FirebaseOptions(
    apiKey: 'demo-key',
    appId: '1:000000000000:android:0000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'demo-nikah',
  );
}
