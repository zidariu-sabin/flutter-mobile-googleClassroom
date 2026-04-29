import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user_profile.dart';
import '../services/service_scope.dart';
import '../utils/validators.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _imagePicker = ImagePicker();

  bool _isSaving = false;
  bool _initializedDescription = false;
  XFile? _selectedImage;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (image == null || !mounted) {
      return;
    }

    setState(() {
      _selectedImage = image;
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final services = ServiceScope.of(context);
    final user = services.authService.currentUser;
    if (user == null) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await services.profileService.saveProfile(
        uid: user.uid,
        email: user.email,
        description: _descriptionController.text,
        image: _selectedImage,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _selectedImage = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = ServiceScope.of(context);
    final user = services.authService.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('You must be logged in to edit your profile.')),
      );
    }

    return StreamBuilder(
      stream: services.profileService.watchProfile(user.uid),
      builder: (context, snapshot) {
        final profile = snapshot.data;
        if (!_initializedDescription) {
          _descriptionController.text = profile?.description ?? '';
          _initializedDescription = true;
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Edit Profile')),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundImage: _buildImage(profile),
                        child: _selectedImage == null &&
                                (profile?.photoUrl == null ||
                                    profile!.photoUrl!.isEmpty)
                            ? const Icon(Icons.person, size: 40)
                            : null,
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Choose profile picture'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Profile description',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            hintText: 'Tell others a few words about yourself.',
                          ),
                          validator: (value) =>
                              validateRequired(value, 'Description'),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          child: _isSaving
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Save profile'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  ImageProvider<Object>? _buildImage(UserProfile? profile) {
    if (_selectedImage != null) {
      return FileImage(File(_selectedImage!.path));
    }
    final photoUrl = profile?.photoUrl;
    if (photoUrl == null || photoUrl.isEmpty) {
      return null;
    }
    return NetworkImage(photoUrl);
  }
}
