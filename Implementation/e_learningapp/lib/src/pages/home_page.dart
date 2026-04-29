import 'package:flutter/material.dart';

import '../models/auth_user.dart';
import '../services/service_scope.dart';
import '../widgets/app_drawer.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.user,
  });

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final profileService = ServiceScope.of(context).profileService;

    return StreamBuilder(
      stream: profileService.watchProfile(user.uid),
      builder: (context, snapshot) {
        final profile = snapshot.data;

        return Scaffold(
          appBar: AppBar(
            title: const Text('E-Learning Home'),
            backgroundColor: Theme.of(context).colorScheme.surface,
          ),
          drawer: AppDrawer(user: user, profile: profile),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Hello, ${user.email}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'This is a simple starting point for your mobile e-learning app.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: const [
                  _HomeCard(
                    icon: Icons.menu_book_outlined,
                    title: 'My Courses',
                    subtitle: 'A placeholder area for enrolled lessons.',
                  ),
                  _HomeCard(
                    icon: Icons.task_alt_outlined,
                    title: 'Assignments',
                    subtitle: 'Track upcoming quizzes and submissions.',
                  ),
                  _HomeCard(
                    icon: Icons.show_chart_outlined,
                    title: 'Progress',
                    subtitle: 'Review your learning activity and milestones.',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(subtitle),
            ],
          ),
        ),
      ),
    );
  }
}
