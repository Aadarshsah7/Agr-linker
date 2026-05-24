import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../data/mock_db.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/toast_widget.dart';

class VendorProductDetail extends StatelessWidget {
  final String productId;

  const VendorProductDetail({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final product = context.watch<ProductProvider>().products.firstWhere(
      (p) => p['id'] == productId,
      orElse: () => <String, dynamic>{},
    );

    if (product.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: AppColors.s6,
            ),
            const SizedBox(height: 12),
            const Text('Product not found.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => context.go('/vendor'),
              child: const Text('Back to marketplace'),
            ),
          ],
        ),
      );
    }

    final vendorProvince = context.watch<AuthProvider>().province;
    final delivery = MockDB.getDeliveryTime(
      product['province'],
      vendorProvince,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () => context.go('/vendor'),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to Marketplace'),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 760;
              final media = _ProductMedia(product: product);
              final details = _ProductDetails(
                product: product,
                delivery: delivery,
                onAdd: () {
                  context.read<CartProvider>().addItem(product);
                  ToastService.show(
                    context,
                    '${product['name']} added to cart',
                  );
                },
              );
              final farmer = _FarmerDetails(product: product);

              if (isNarrow) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(child: media),
                        const SizedBox(height: 24),
                        details,
                        const SizedBox(height: 24),
                        farmer,
                      ],
                    ),
                  ),
                );
              }

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      media,
                      const SizedBox(width: 32),
                      Expanded(flex: 2, child: details),
                      const SizedBox(width: 24),
                      Expanded(child: farmer),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProductMedia extends StatelessWidget {
  final Map<String, dynamic> product;

  const _ProductMedia({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 132,
      height: 132,
      decoration: BoxDecoration(
        color: AppColors.s9,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.s8),
      ),
      child: Center(
        child: Text(product['emoji'], style: const TextStyle(fontSize: 64)),
      ),
    );
  }
}

class _ProductDetails extends StatelessWidget {
  final Map<String, dynamic> product;
  final String delivery;
  final VoidCallback onAdd;

  const _ProductDetails({
    required this.product,
    required this.delivery,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusBadge(status: product['status']),
            Text(
              product['category'],
              style: const TextStyle(
                color: AppColors.s5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          product['name'],
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Rs.${product['pricePerKg']} / kg',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.g2,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            _Fact(
              icon: Icons.inventory_2,
              text: '${product['stock']} kg stock',
            ),
            _Fact(icon: Icons.spa, text: '${product['freshness']} fresh'),
            _Fact(icon: Icons.star, text: 'Grade ${product['grade']}'),
            _Fact(icon: Icons.local_shipping, text: '$delivery delivery'),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          product['description'],
          style: const TextStyle(color: AppColors.s4, height: 1.45),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_shopping_cart, size: 18),
          label: const Text('Add to Cart'),
        ),
      ],
    );
  }
}

class _FarmerDetails extends StatelessWidget {
  final Map<String, dynamic> product;

  const _FarmerDetails({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.s9,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.s8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Farmer Details',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _Fact(icon: Icons.person, text: product['farmer']),
          const SizedBox(height: 8),
          _Fact(icon: Icons.hub, text: product['hub']),
          const SizedBox(height: 8),
          _Fact(icon: Icons.location_on, text: product['province']),
          const SizedBox(height: 8),
          _Fact(icon: Icons.map, text: product['district']),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Fact({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.s5),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: AppColors.s4, fontSize: 13)),
      ],
    );
  }
}
