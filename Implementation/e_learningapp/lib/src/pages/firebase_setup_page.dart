import 'package:flutter/material.dart';

class FirebaseSetupPage extends StatelessWidget {
  const FirebaseSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Firebase setup required')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          Text(
            'Firebase is currently disabled for this run. Use local emulators or add real project credentials before authentication and profile storage can run.',
          ),
          SizedBox(height: 16),
          Text('For local emulator mode:'),
          SizedBox(height: 8),
          Text(
            '1. Run the Firebase emulators from Implementation/e_learningapp/.',
          ),
          Text(
            '2. Launch the app with --dart-define=USE_FIREBASE_EMULATORS=true if you disabled the default emulator mode.',
          ),
          Text(
            '3. The app uses 127.0.0.1 for desktop/web and 10.0.2.2 for the Android emulator by default. Override FIREBASE_EMULATOR_HOST only when you need a different host.',
          ),
          SizedBox(height: 16),
          Text('For a real Firebase project instead:'),
          SizedBox(height: 8),
          Text('1. Create or open your Firebase project.'),
          Text(
            '2. Register Android app id com.example.e_learningapp and place google-services.json in android/app/.',
          ),
          Text(
            '3. Replace the placeholder values in lib/src/firebase_options.dart or regenerate that file with FlutterFire CLI, then run with --dart-define=USE_FIREBASE_EMULATORS=false.',
          ),
        ],
      ),
    );
  }
}
