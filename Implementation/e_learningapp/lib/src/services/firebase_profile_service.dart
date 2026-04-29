import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user_profile.dart';
import 'profile_service.dart';

class FirebaseProfileService implements ProfileService {
  FirebaseProfileService({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    Duration requestTimeout = const Duration(seconds: 15),
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance,
       _requestTimeout = requestTimeout;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final Duration _requestTimeout;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) {
        return null;
      }

      return UserProfile.fromMap(snapshot.id, data);
    });
  }

  @override
  Future<void> createUserProfile({required String uid, required String email}) {
    return _users
        .doc(uid)
        .set({
          'email': email,
          'description': '',
          'photoUrl': null,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true))
        .timeout(_requestTimeout);
  }

  @override
  Future<void> saveProfile({
    required String uid,
    required String email,
    required String description,
    XFile? image,
  }) async {
    String? photoUrl;
    if (image != null) {
      photoUrl = await _uploadProfileImage(uid, image);
    }

    final data = <String, Object?>{
      'email': email,
      'description': description.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (photoUrl != null) {
      data['photoUrl'] = photoUrl;
    }

    await _users
        .doc(uid)
        .set(data, SetOptions(merge: true))
        .timeout(_requestTimeout);
  }

  Future<String> _uploadProfileImage(String uid, XFile image) async {
    final file = File(image.path);
    final reference = _storage.ref().child('profile_pictures/$uid.jpg');

    await reference.putFile(file).timeout(_requestTimeout);
    return reference.getDownloadURL().timeout(_requestTimeout);
  }
}
