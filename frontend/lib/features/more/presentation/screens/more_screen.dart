import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../market/presentation/screens/market_screen.dart';
import '../../../livestock/presentation/screens/livestock_screen.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('More'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Profile Section
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                  child: Icon(
                    Icons.person,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                title: const Text('Profile'),
                subtitle: const Text('Manage your account and settings'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            
            // Market Section
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.orange.withOpacity(0.2),
                  child: const Icon(
                    Icons.store,
                    color: Colors.orange,
                  ),
                ),
                title: const Text('Market'),
                subtitle: const Text('Browse vegetables, fruits, and grains'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const MarketScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            
            // Livestock Section
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.green.withOpacity(0.2),
                  child: const Icon(
                    Icons.pets,
                    color: Colors.green,
                  ),
                ),
                title: const Text('Livestock'),
                subtitle: const Text('Manage your animals and health records'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const LivestockScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            
            // Additional Options
            _MoreOption(
              icon: Icons.notifications,
              title: 'Notifications',
              subtitle: 'Manage your notification preferences',
              onTap: () {
                // TODO: Navigate to notifications
              },
            ),
            const SizedBox(height: 8),
            
            _MoreOption(
              icon: Icons.language,
              title: 'Language',
              subtitle: 'Change app language',
              onTap: () {
                // TODO: Navigate to language settings
              },
            ),
            const SizedBox(height: 8),
            
            _MoreOption(
              icon: Icons.help,
              title: 'Help & Support',
              subtitle: 'Get help and contact support',
              onTap: () {
                // TODO: Navigate to help
              },
            ),
            const SizedBox(height: 8),
            
            _MoreOption(
              icon: Icons.info,
              title: 'About',
              subtitle: 'App version and information',
              onTap: () {
                // TODO: Navigate to about
              },
            ),
            const SizedBox(height: 8),
            
            _MoreOption(
              icon: Icons.feedback,
              title: 'Feedback',
              subtitle: 'Send us your feedback and suggestions',
              onTap: () {
                // TODO: Navigate to feedback
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreOption extends StatelessWidget {
  const _MoreOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.grey[200],
          child: Icon(
            icon,
            color: Colors.grey[700],
          ),
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
