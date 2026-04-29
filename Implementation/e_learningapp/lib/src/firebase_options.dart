import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: 'YOUR_ANDROID_APP_ID',
    messagingSenderId: 'YOUR_ANDROID_MESSAGING_SENDER_ID',
    projectId: 'YOUR_FIREBASE_PROJECT_ID',
    storageBucket: 'YOUR_FIREBASE_STORAGE_BUCKET',
  );

  static bool get isConfigured {
    const placeholders = <String>{
      'YOUR_ANDROID_API_KEY',
      'YOUR_ANDROID_APP_ID',
      'YOUR_ANDROID_MESSAGING_SENDER_ID',
      'YOUR_FIREBASE_PROJECT_ID',
      'YOUR_FIREBASE_STORAGE_BUCKET',
    };

    return !placeholders.contains(android.apiKey) &&
        !placeholders.contains(android.appId) &&
        !placeholders.contains(android.messagingSenderId) &&
        !placeholders.contains(android.projectId) &&
        !placeholders.contains(android.storageBucket);
  }

  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are configured only for Android.',
        );
    }
  }
}
