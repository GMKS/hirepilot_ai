import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have only been configured for Android. '
          'Add this platform in Firebase and rerun flutterfire configure.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAQKJnTgPIHeu7maYCEBC6PQjov6wsVe24',
    appId: '1:1046968591039:android:d2fe415e73affc1e59dc0a',
    messagingSenderId: '1046968591039',
    projectId: 'hirepilot-c822b',
    storageBucket: 'hirepilot-c822b.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBhdZQyM7w6o3L131aeAsPEXW1UcXq8PJg',
    appId: '1:1046968591039:web:56cafcb66022568959dc0a',
    messagingSenderId: '1046968591039',
    projectId: 'hirepilot-c822b',
    authDomain: 'hirepilot-c822b.firebaseapp.com',
    storageBucket: 'hirepilot-c822b.firebasestorage.app',
    measurementId: 'G-76X1CY3W3X',
  );
}
