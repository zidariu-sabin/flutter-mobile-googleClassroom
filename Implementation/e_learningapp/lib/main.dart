import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/firebase_options.dart';
import 'src/services/firebase_auth_service.dart';
import 'src/services/firebase_profile_service.dart';

const _useFirebaseEmulators = bool.fromEnvironment(
  'USE_FIREBASE_EMULATORS',
  defaultValue: true,
);
const _emulatorProjectId = String.fromEnvironment(
  'FIREBASE_EMULATOR_PROJECT_ID',
  defaultValue: 'demo-e-learningapp',
);
const _emulatorHostOverride = String.fromEnvironment(
  'FIREBASE_EMULATOR_HOST',
  defaultValue: '',
);
const _authEmulatorPort = int.fromEnvironment(
  'FIREBASE_AUTH_EMULATOR_PORT',
  defaultValue: 9099,
);
const _firestoreEmulatorPort = int.fromEnvironment(
  'FIREBASE_FIRESTORE_EMULATOR_PORT',
  defaultValue: 8080,
);
const _storageEmulatorPort = int.fromEnvironment(
  'FIREBASE_STORAGE_EMULATOR_PORT',
  defaultValue: 9199,
);
const _emulatorStorageBucket = String.fromEnvironment(
  'FIREBASE_STORAGE_BUCKET',
  defaultValue: 'demo-e-learningapp.firebasestorage.app',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final firebaseConfigured = await _initializeFirebase();

  runApp(
    ELearningApp(
      firebaseConfigured: firebaseConfigured,
      authService: firebaseConfigured ? FirebaseAuthService() : null,
      profileService: firebaseConfigured ? FirebaseProfileService() : null,
    ),
  );
}

Future<bool> _initializeFirebase() async {
  if (_useFirebaseEmulators) {
    final emulatorHost = _resolveEmulatorHost();

    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: '12345',
          appId: '1:1:android:1',
          messagingSenderId: '1234567890',
          projectId: _emulatorProjectId,
          storageBucket: _emulatorStorageBucket,
        ),
      );
    }

    await FirebaseAuth.instance.useAuthEmulator(
      emulatorHost,
      _authEmulatorPort,
      automaticHostMapping: false,
    );
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
      sslEnabled: false,
    );
    FirebaseFirestore.instance.useFirestoreEmulator(
      emulatorHost,
      _firestoreEmulatorPort,
      automaticHostMapping: false,
    );
    await FirebaseStorage.instance.useStorageEmulator(
      emulatorHost,
      _storageEmulatorPort,
      automaticHostMapping: false,
    );
    return true;
  }

  final firebaseConfigured = DefaultFirebaseOptions.isConfigured;
  if (firebaseConfigured && Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  return firebaseConfigured;
}

String _resolveEmulatorHost() {
  if (_emulatorHostOverride.isNotEmpty) {
    return _emulatorHostOverride;
  }

  if (kIsWeb) {
    return '127.0.0.1';
  }

  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return '10.0.2.2';
    case TargetPlatform.iOS:
    case TargetPlatform.linux:
    case TargetPlatform.macOS:
    case TargetPlatform.windows:
    case TargetPlatform.fuchsia:
      return '127.0.0.1';
  }
}
