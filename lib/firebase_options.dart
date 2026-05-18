// Generated for the DWAC project.
//
// Values below are intentionally non-secret demo placeholders. They are valid
// enough to satisfy `Firebase.initializeApp` so the SDK can boot, but the
// actual reads/writes are redirected to the local Firebase emulators (see
// `lib/main.dart`). When you want to point the app at real Firebase Cloud,
// regenerate this file with:
//
//     dart pub global activate flutterfire_cli
//     flutterfire configure
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBm5RqqUD88x3BfaPhfFyUwJNveeoBELfE',
    appId: '1:568725747435:web:467b2f5e8b31c9c23670ae',
    messagingSenderId: '568725747435',
    projectId: 'dwac-f71a3',
    authDomain: 'dwac-f71a3.firebaseapp.com',
    storageBucket: 'dwac-f71a3.firebasestorage.app',
    measurementId: 'G-LB9008FF8F',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAe-HnfWvadf33kLFlU9Xis1GyehBZWvyY',
    appId: '1:568725747435:android:d4dad905345396da3670ae',
    messagingSenderId: '568725747435',
    projectId: 'dwac-f71a3',
    storageBucket: 'dwac-f71a3.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'demo-api-key',
    appId: '1:0000000000:ios:0000000000000000000000',
    messagingSenderId: '0000000000',
    projectId: 'demo-dwac',
    storageBucket: 'demo-dwac.appspot.com',
    iosBundleId: 'com.dwac.dwac',
  );
}