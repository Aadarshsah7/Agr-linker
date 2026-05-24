import 'package:flutter/material.dart';
import '../../data/mock_db.dart';
import '../../theme/app_colors.dart';
import '../../widgets/status_badge.dart';

class AdminUsers extends StatelessWidget {
  const AdminUsers({super.key});

  @override
  Widget build(BuildContext context) {
    final farmers = MockDB.users.where((u) => u['role'] == 'farmer').toList();
    final vendors = MockDB.users.where((u) => u['role'] == 'vendor').toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Users Management',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.s1,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final farmerCard = _UserGroupCard(
                  title: 'Farmers',
                  users: farmers,
                  color: AppColors.g1,
                );
                final vendorCard = _UserGroupCard(
                  title: 'Vendors',
                  users: vendors,
                  color: AppColors.a1,
                );

                if (constraints.maxWidth < 820) {
                  return ListView(
                    children: [
                      SizedBox(height: 360, child: farmerCard),
                      const SizedBox(height: 16),
                      SizedBox(height: 360, child: vendorCard),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: farmerCard),
                    const SizedBox(width: 16),
                    Expanded(child: vendorCard),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UserGroupCard extends StatelessWidget {
  final String title;
  final List<Map<String, dynamic>> users;
  final Color color;

  const _UserGroupCard({
    required this.title,
    required this.users,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color,
                    child: Text(
                      user['name'][0],
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(user['name']),
                  subtitle: Text('${user['shop']} • ${user['province']}'),
                  trailing: StatusBadge(status: user['status'] ?? 'Active'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
