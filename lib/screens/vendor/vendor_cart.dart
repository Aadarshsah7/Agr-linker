import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/toast_widget.dart';

class VendorCart extends StatelessWidget {
  const VendorCart({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final auth = context.read<AuthProvider>();

    if (cart.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 52,
              color: AppColors.s6,
            ),
            const SizedBox(height: 12),
            const Text(
              'Your cart is empty',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add produce from the marketplace to start an order.',
              style: TextStyle(color: AppColors.s5),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/vendor'),
              child: const Text('Browse marketplace'),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 760;
        final items = _CartItems(cart: cart, shrinkWrap: isNarrow);
        final summary = _OrderSummary(
          total: cart.total,
          onCheckout: () async {
            final orderIds = await cart.checkout(auth.currentUser!);
            if (!context.mounted) return;
            ToastService.show(context, 'Order placed: $orderIds');
            context.go('/vendor/orders');
          },
        );

        if (isNarrow) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [items, const SizedBox(height: 16), summary],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: items),
              const SizedBox(width: 24),
              Expanded(child: summary),
            ],
          ),
        );
      },
    );
  }
}

class _CartItems extends StatelessWidget {
  final CartProvider cart;
  final bool shrinkWrap;

  const _CartItems({required this.cart, required this.shrinkWrap});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      itemCount: cart.items.length,
      itemBuilder: (context, index) {
        final item = cart.items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Text(
                  item.product['emoji'],
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.product['name'],
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rs.${item.product['pricePerKg']} / kg',
                        style: const TextStyle(color: AppColors.s5),
                      ),
                      Text(
                        'Subtotal: Rs.${item.subtotal.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.g2,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                _QuantityStepper(
                  quantity: item.quantity,
                  onDecrease: () =>
                      cart.updateQty(item.product['id'], item.quantity - 1),
                  onIncrease: () =>
                      cart.updateQty(item.product['id'], item.quantity + 1),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _QuantityStepper({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Decrease quantity',
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: onDecrease,
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        IconButton(
          tooltip: 'Increase quantity',
          icon: const Icon(Icons.add_circle_outline),
          onPressed: onIncrease,
        ),
      ],
    );
  }
}

class _OrderSummary extends StatelessWidget {
  final double total;
  final Future<void> Function() onCheckout;

  const _OrderSummary({required this.total, required this.onCheckout});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Order Summary',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total'),
                Text(
                  'Rs.${total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.g2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onCheckout,
              icon: const Icon(Icons.lock_rounded, size: 18),
              label: const Text('Checkout'),
            ),
          ],
        ),
      ),
    );
  }
}
