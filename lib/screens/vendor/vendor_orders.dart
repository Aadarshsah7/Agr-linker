import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/status_badge.dart';

class VendorOrders extends StatelessWidget {
  const VendorOrders({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final allOrders = context.watch<OrderProvider>().orders;
    final vendorOrders = allOrders
        .where((o) => o['vendorId'] == auth.currentUser!['id'])
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Orders',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.s1,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: vendorOrders.isEmpty
                ? const Center(child: Text('No orders found.'))
                : ListView.builder(
                    itemCount: vendorOrders.length,
                    itemBuilder: (context, index) {
                      final order = vendorOrders[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Wrap(
                            spacing: 16,
                            runSpacing: 12,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SizedBox(
                                width: 280,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${order['id']} - ${order['productName']}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Total: Rs.${order['total']} • ${order['date']}',
                                      style: const TextStyle(
                                        color: AppColors.s5,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(status: order['status']),
                              ElevatedButton.icon(
                                onPressed: () => context.go(
                                  '/vendor/tracking/${order['id']}',
                                ),
                                icon: const Icon(Icons.route_rounded, size: 16),
                                label: const Text('Track'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  textStyle: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
