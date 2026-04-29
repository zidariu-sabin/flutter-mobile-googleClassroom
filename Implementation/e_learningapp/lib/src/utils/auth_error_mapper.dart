import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

String mapAuthError(Object error) {
  if (error is TimeoutException) {
    return 'The request timed out. Check whether the Firebase emulators are running and reachable.';
  }

  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'This email address is already in use.';
      case 'weak-password':
        return 'Choose a stronger password with at least 6 characters.';
      case 'requires-recent-login':
        return 'Please log in again before changing your password.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
    }

    return error.message ?? 'Authentication failed. Please try again.';
  }

  if (error is FirebaseException) {
    return error.message ?? 'Firebase request failed. Please try again.';
  }

  if (error is StateError) {
    return error.message;
  }

  return 'Something went wrong. Please try again.';
}
