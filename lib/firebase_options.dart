// PLACEHOLDER — replace by running `flutterfire configure`.
//
// This file exists only so the project compiles while
// `AppConstants.useMockBackend` is true. `main.dart` does NOT call
// `Firebase.initializeApp` in mock mode, so these values are never read.
//
// When you are ready to connect Firebase:
//   1. Create the Firebase project + Android app (applicationId
//      `com.theekkart.customer`).
//   2. `dart pub global activate flutterfire_cli`
//   3. `flutterfire configure` — this overwrites this file with real values
//      and drops `android/app/google-services.json` in place.
//   4. Set `AppConstants.useMockBackend = false`.
//
// See FIREBASE_SETUP.md for the full checklist.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web is out of scope for THEEKKART Phase 1.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return _placeholder;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for '
          '$defaultTargetPlatform. Run `flutterfire configure`.',
        );
    }
  }

  static const FirebaseOptions _placeholder = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
    storageBucket: 'REPLACE_ME',
  );
}
