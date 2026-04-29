import 'dart:async';

import 'package:e_learningapp/src/app.dart';
import 'package:e_learningapp/src/models/auth_user.dart';
import 'package:e_learningapp/src/models/user_profile.dart';
import 'package:e_learningapp/src/services/auth_service.dart';
import 'package:e_learningapp/src/services/profile_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  testWidgets('unauthenticated app shows login flow', (tester) async {
    await tester.pumpWidget(
      ELearningApp(
        firebaseConfigured: true,
        authService: FakeAuthService(),
        profileService: FakeProfileService(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('authenticated app shows home page', (tester) async {
    await tester.pumpWidget(
      ELearningApp(
        firebaseConfigured: true,
        authService: FakeAuthService(
          initialUser: const AuthUser(
            uid: 'user-1',
            email: 'student@example.com',
          ),
        ),
        profileService: FakeProfileService(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('E-Learning Home'), findsOneWidget);
    expect(find.textContaining('student@example.com'), findsOneWidget);
  });

  testWidgets('drawer contains requested options', (tester) async {
    await tester.pumpWidget(
      ELearningApp(
        firebaseConfigured: true,
        authService: FakeAuthService(
          initialUser: const AuthUser(
            uid: 'user-1',
            email: 'student@example.com',
          ),
        ),
        profileService: FakeProfileService(),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('My Account'), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
  });
}

class FakeAuthService implements AuthService {
  FakeAuthService({AuthUser? initialUser}) : _currentUser = initialUser;

  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _currentUser;

  @override
  Stream<AuthUser?> authStateChanges() {
    return Stream.multi((controller) {
      controller.add(_currentUser);
      final subscription = _controller.stream.listen(controller.add);
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<AuthUser> register({
    required String email,
    required String password,
  }) async {
    final user = AuthUser(uid: 'registered-user', email: email);
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final user = AuthUser(uid: 'signed-in-user', email: email);
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
    _controller.add(null);
  }
}

class FakeProfileService implements ProfileService {
  FakeProfileService({Map<String, UserProfile>? profiles})
    : _profiles = profiles ?? <String, UserProfile>{};

  final Map<String, UserProfile> _profiles;

  @override
  Future<void> createUserProfile({
    required String uid,
    required String email,
  }) async {
    _profiles[uid] = UserProfile(
      uid: uid,
      email: email,
      description: '',
    );
  }

  @override
  Future<void> saveProfile({
    required String uid,
    required String email,
    required String description,
    XFile? image,
  }) async {
    _profiles[uid] = UserProfile(
      uid: uid,
      email: email,
      description: description,
      photoUrl: image?.path,
    );
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return Stream.value(_profiles[uid]);
  }
}
