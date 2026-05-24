import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/chart_widget.dart';
import '../../data/mock_db.dart';

class FarmerEarnings extends StatelessWidget {
  const FarmerEarnings({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;
    final earningsData = MockDB.farmerEarnings[user['id']] ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Earnings & Payments',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.s1,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Lifetime Earnings',
                    style: TextStyle(color: AppColors.s5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user['paid'] ?? 'Rs.0',
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: AppColors.g2,
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Monthly Overview',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 300,
                    child: buildEarningsChart(earningsData),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
