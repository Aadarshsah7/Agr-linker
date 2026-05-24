import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../data/mock_db.dart';
import '../../providers/order_provider.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/chart_widget.dart';
import '../../widgets/responsive_grid.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>().products;
    final orders = context.watch<OrderProvider>().orders;
    final farmers = MockDB.users.where((u) => u['role'] == 'farmer').length;
    final vendors = MockDB.users.where((u) => u['role'] == 'vendor').length;
    final revenue = orders.fold<double>(
      0,
      (sum, order) => sum + ((order['total'] as num?)?.toDouble() ?? 0),
    );
    final bagmatiInventory = products
        .where((p) => p['province'] == 'Bagmati')
        .fold<double>(0, (sum, p) => sum + ((p['stock'] as num).toDouble()));
    final madheshInventory = products
        .where((p) => p['province'] == 'Madhesh')
        .fold<double>(0, (sum, p) => sum + ((p['stock'] as num).toDouble()));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Admin Dashboard',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.s1,
            ),
          ),
          const SizedBox(height: 24),
          ResponsiveGrid(
            minItemWidth: 220,
            children: [
              _buildStatCard(
                'Total Farmers',
                '$farmers',
                Icons.people,
                AppColors.g2,
              ),
              _buildStatCard(
                'Total Vendors',
                '$vendors',
                Icons.store,
                AppColors.a1,
              ),
              _buildStatCard(
                'Total Orders',
                '${orders.length}',
                Icons.receipt,
                AppColors.b1,
              ),
              _buildStatCard(
                'Revenue',
                'Rs.${NumberFormat('#,##0').format(revenue)}',
                Icons.attach_money,
                AppColors.g3,
              ),
              _buildStatCard(
                'Active Hubs',
                '${MockDB.hubs.length}',
                Icons.business,
                AppColors.s5,
              ),
              _buildStatCard(
                'Inventory',
                '${(bagmatiInventory + madheshInventory).toStringAsFixed(0)} kg',
                Icons.inventory_2,
                AppColors.a1,
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final charts = [
                _ChartCard(
                  title: 'Province Inventory',
                  child: buildProvinceInventoryChart(),
                ),
                _ChartCard(
                  title: 'Orders by Status',
                  child: buildOrdersPieChart(),
                ),
              ];

              if (constraints.maxWidth < 840) {
                return Column(
                  children: [charts[0], const SizedBox(height: 16), charts[1]],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: charts[0]),
                  const SizedBox(width: 24),
                  Expanded(child: charts[1]),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.s8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(color: AppColors.s5, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _ChartCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            SizedBox(height: 220, child: child),
          ],
        ),
      ),
    );
  }
}
