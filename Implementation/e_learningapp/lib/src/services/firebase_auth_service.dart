import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/auth_user.dart';
import 'auth_service.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({
    FirebaseAuth? firebaseAuth,
    Duration requestTimeout = const Duration(seconds: 15),
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _requestTimeout = requestTimeout;

  final FirebaseAuth _firebaseAuth;
  final Duration _requestTimeout;

  @override
  Stream<AuthUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(_mapUser);
  }

  @override
  AuthUser? get currentUser => _mapUser(_firebaseAuth.currentUser);

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth
        .signInWithEmailAndPassword(email: email, password: password)
        .timeout(_requestTimeout);

    final user = _mapUser(credential.user);
    if (user == null) {
      throw StateError('Login succeeded, but no user was returned.');
    }

    return user;
  }

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth
        .createUserWithEmailAndPassword(email: email, password: password)
        .timeout(_requestTimeout);

    final user = _mapUser(credential.user);
    if (user == null) {
      throw StateError('Registration succeeded, but no user was returned.');
    }

    return user;
  }

  @override
  Future<void> signOut() {
    return _firebaseAuth.signOut().timeout(_requestTimeout);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null || user.email == null) {
      throw StateError('You must be logged in with an email account.');
    }

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );

    await user
        .reauthenticateWithCredential(credential)
        .timeout(_requestTimeout);
    await user.updatePassword(newPassword).timeout(_requestTimeout);
  }

  AuthUser? _mapUser(User? user) {
    if (user == null || user.email == null) {
      return null;
    }

    return AuthUser(uid: user.uid, email: user.email!);
  }
}
