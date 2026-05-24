import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/chart_widget.dart';
import '../../data/mock_db.dart';
import '../../widgets/responsive_grid.dart';
import '../../widgets/status_badge.dart';

class FarmerDashboard extends StatelessWidget {
  const FarmerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;
    final products = context
        .watch<ProductProvider>()
        .products
        .where((p) => p['farmerId'] == user['id'])
        .toList();
    final orders = context
        .watch<OrderProvider>()
        .orders
        .where((o) => o['farmerId'] == user['id'])
        .toList();
    final earningsData = MockDB.farmerEarnings[user['id']] ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, ${user['name']}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.s1,
            ),
          ),
          const SizedBox(height: 24),
          ResponsiveGrid(
            minItemWidth: 210,
            children: [
              _buildStatCard(
                'Total Earnings',
                user['paid'] ?? 'Rs.0',
                'Lifetime',
                Icons.account_balance_wallet,
                AppColors.g2,
              ),
              _buildStatCard(
                'Active Listings',
                products.length.toString(),
                'Products',
                Icons.inventory,
                AppColors.a1,
              ),
              _buildStatCard(
                'Orders Received',
                orders.length.toString(),
                'Total',
                Icons.receipt_long,
                AppColors.b1,
              ),
              _buildStatCard(
                'Trust Score',
                (user['score'] ?? 0).toString(),
                'Out of 5.0',
                Icons.star,
                AppColors.g3,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Earnings Overview',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 280,
                    child: buildEarningsChart(earningsData),
                  ),
                ],
              ),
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
                    'Recent Orders',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  if (orders.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text('No orders received yet.')),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: orders.take(5).length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return ListTile(
                          leading: const Icon(
                            Icons.shopping_bag,
                            color: AppColors.s5,
                          ),
                          title: Text(
                            '${order['id']} - ${order['productName']}',
                          ),
                          subtitle: Text(
                            'Qty: ${order['qty']} • Rs.${order['total']}',
                          ),
                          trailing: StatusBadge(status: order['status']),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    String sub,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.s8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              Text(
                sub,
                style: const TextStyle(fontSize: 11, color: AppColors.s6),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.s5),
          ),
        ],
      ),
    );
  }
}
