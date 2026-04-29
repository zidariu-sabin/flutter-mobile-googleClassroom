import 'package:flutter/material.dart';

import '../models/auth_user.dart';
import '../models/user_profile.dart';
import '../pages/edit_profile_page.dart';
import '../pages/my_account_page.dart';
import '../services/service_scope.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.user,
    required this.profile,
  });

  final AuthUser user;
  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final authService = ServiceScope.of(context).authService;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(
                profile?.description.isNotEmpty == true
                    ? profile!.description
                    : 'E-Learning Student',
              ),
              accountEmail: Text(user.email),
              currentAccountPicture: CircleAvatar(
                backgroundImage: _buildImageProvider(profile?.photoUrl),
                child: profile?.photoUrl == null
                    ? const Icon(Icons.person, size: 32)
                    : null,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.manage_accounts_outlined),
              title: const Text('My Account'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MyAccountPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit Profile'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const EditProfilePage()),
                );
              },
            ),
            const Spacer(),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                Navigator.of(context).pop();
                await authService.signOut();
              },
            ),
          ],
        ),
      ),
    );
  }

  ImageProvider<Object>? _buildImageProvider(String? photoUrl) {
    if (photoUrl == null || photoUrl.isEmpty) {
      return null;
    }
    return NetworkImage(photoUrl);
  }
}
