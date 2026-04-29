import 'package:flutter/material.dart';

import 'pages/auth_gate.dart';
import 'pages/firebase_setup_page.dart';
import 'services/auth_service.dart';
import 'services/profile_service.dart';
import 'services/service_scope.dart';

class ELearningApp extends StatelessWidget {
  const ELearningApp({
    super.key,
    required this.firebaseConfigured,
    this.authService,
    this.profileService,
  }) : assert(
         !firebaseConfigured || (authService != null && profileService != null),
         'Configured apps require auth and profile services.',
       );

  final bool firebaseConfigured;
  final AuthService? authService;
  final ProfileService? profileService;

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
      scaffoldBackgroundColor: const Color(0xFFF3F7FB),
      useMaterial3: true,
    );

    final home = firebaseConfigured
        ? ServiceScope(
            authService: authService!,
            profileService: profileService!,
            child: const AuthGate(),
          )
        : const FirebaseSetupPage();

    return MaterialApp(
      title: 'E-Learning App',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: home,
    );
  }
}
