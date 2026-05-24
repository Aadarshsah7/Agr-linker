import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/status_badge.dart';

class VendorTracking extends StatelessWidget {
  final String? orderId;

  const VendorTracking({super.key, this.orderId});

  @override
  Widget build(BuildContext context) {
    if (orderId == null) return const _TrackingOverview();

    final order = context.watch<OrderProvider>().orders.firstWhere(
      (o) => o['id'] == orderId,
      orElse: () => <String, dynamic>{},
    );

    if (order.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.route_outlined, size: 48, color: AppColors.s6),
            const SizedBox(height: 12),
            const Text('Order not found.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.go('/vendor/orders'),
              child: const Text('Back to orders'),
            ),
          ],
        ),
      );
    }

    final tracking = List<Map<String, dynamic>>.from(order['tracking'] ?? []);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/vendor/orders'),
              ),
              Text(
                'Tracking: $orderId',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.s1,
                ),
              ),
              StatusBadge(status: order['status']),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  _OrderFact(label: 'Product', value: order['productName']),
                  _OrderFact(label: 'Farmer', value: order['farmerName']),
                  _OrderFact(label: 'Hub', value: order['hub']),
                  _OrderFact(label: 'Delivery', value: order['delivery']),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: tracking.length,
              itemBuilder: (context, index) {
                return _TrackingStep(
                  step: tracking[index],
                  isLast: index == tracking.length - 1,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackingOverview extends StatelessWidget {
  const _TrackingOverview();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final orders = context
        .watch<OrderProvider>()
        .orders
        .where((o) => o['vendorId'] == auth.currentUser!['id'])
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tracking',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.s1,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: orders.isEmpty
                ? const Center(child: Text('No orders available to track.'))
                : ListView.builder(
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(
                            '${order['id']} - ${order['productName']}',
                          ),
                          subtitle: Text(
                            '${order['hub']} • ${order['delivery']}',
                          ),
                          trailing: Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              StatusBadge(status: order['status']),
                              IconButton(
                                tooltip: 'Open tracking',
                                onPressed: () => context.go(
                                  '/vendor/tracking/${order['id']}',
                                ),
                                icon: const Icon(Icons.arrow_forward_rounded),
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

class _TrackingStep extends StatelessWidget {
  final Map<String, dynamic> step;
  final bool isLast;

  const _TrackingStep({required this.step, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final done = step['done'] as bool;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: done ? AppColors.g3 : AppColors.s8,
                shape: BoxShape.circle,
              ),
              child: Icon(
                done ? Icons.check_rounded : Icons.circle_outlined,
                color: done ? Colors.white : AppColors.s6,
                size: 16,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 42,
                color: done ? AppColors.g3 : AppColors.s8,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step['step'],
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: done ? AppColors.s1 : AppColors.s5,
                  ),
                ),
                if (step['time'] != '—')
                  Text(
                    step['time'],
                    style: const TextStyle(fontSize: 11, color: AppColors.s6),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderFact extends StatelessWidget {
  final String label;
  final String value;

  const _OrderFact({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.s5, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
