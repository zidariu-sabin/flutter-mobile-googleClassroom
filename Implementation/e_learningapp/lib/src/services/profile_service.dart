import 'package:image_picker/image_picker.dart';

import '../models/user_profile.dart';

abstract class ProfileService {
  Stream<UserProfile?> watchProfile(String uid);

  Future<void> createUserProfile({
    required String uid,
    required String email,
  });

  Future<void> saveProfile({
    required String uid,
    required String email,
    required String description,
    XFile? image,
  });
}
