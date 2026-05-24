import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';

class FarmerSettings extends StatelessWidget {
  const FarmerSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.s1,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.notifications, color: AppColors.s5),
              title: const Text('Notifications'),
              subtitle: const Text('Manage notification preferences'),
              trailing: Switch(value: true, onChanged: (v) {}),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.security, color: AppColors.s5),
              title: const Text('Privacy & Security'),
              subtitle: const Text('Update password and security settings'),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.help, color: AppColors.s5),
              title: const Text('Help & Support'),
              subtitle: const Text('Get help and contact support'),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppColors.r1),
              title: const Text(
                'Logout',
                style: TextStyle(color: AppColors.r1),
              ),
              onTap: () {
                context.read<AuthProvider>().logout();
                context.go('/');
              },
            ),
          ),
        ],
      ),
    );
  }
}
