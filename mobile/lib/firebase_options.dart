// Generated manually for Firebase initialization. Update via `flutterfire configure` when available.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web is not configured yet.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError('iOS is not configured yet.');
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError('Desktop is not configured yet.');
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCWe6F6qluU3z_vzCt7j3rEPjR1Td21OhI',
    appId: '1:612408748586:android:d975ecbf1f4c903b727153',
    messagingSenderId: '612408748586',
    projectId: 'personalsecretary-2c41a',
    storageBucket: 'personalsecretary-2c41a.firebasestorage.app',
  );
}
