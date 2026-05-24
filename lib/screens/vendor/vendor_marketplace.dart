import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../data/mock_db.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/product_card.dart';
import '../../widgets/province_filter.dart';
import '../../widgets/toast_widget.dart';

class VendorMarketplace extends StatefulWidget {
  const VendorMarketplace({super.key});

  @override
  State<VendorMarketplace> createState() => _VendorMarketplaceState();
}

class _VendorMarketplaceState extends State<VendorMarketplace> {
  String _category = 'All';
  String _province = 'All';

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final products = context.watch<ProductProvider>().products;
    final vendorProvince = auth.province;

    final filtered = products.where((product) {
      final matchesCategory =
          _category == 'All' || product['category'] == _category;
      final matchesProvince =
          _province == 'All' || product['province'] == _province;
      return matchesCategory && matchesProvince;
    }).toList();

    final sortedProducts = [
      ...filtered.where((p) => p['province'] == vendorProvince),
      ...filtered.where((p) => p['province'] != vendorProvince),
    ];

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Marketplace',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.s1,
            ),
          ),
          const SizedBox(height: 16),
          buildProvinceFirstBanner(vendorProvince),
          _buildFilters(),
          const SizedBox(height: 16),
          Expanded(
            child: sortedProducts.isEmpty
                ? _EmptyMarketplace(onReset: _resetFilters)
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final maxExtent = width < 520 ? width : 300.0;
                      final aspectRatio = width < 520 ? 0.82 : 0.76;

                      return GridView.builder(
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: maxExtent,
                          childAspectRatio: aspectRatio,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: sortedProducts.length,
                        itemBuilder: (context, index) {
                          final product = sortedProducts[index];
                          return ProductCard(
                            product: product,
                            vendorProvince: vendorProvince,
                            onAdd: () {
                              context.read<CartProvider>().addItem(product);
                              ToastService.show(
                                context,
                                '${product['name']} added to cart',
                              );
                            },
                            onTap: () {
                              context.go('/vendor/product/${product['id']}');
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        SizedBox(
          width: 220,
          child: DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: MockDB.categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (value) => setState(() => _category = value ?? 'All'),
          ),
        ),
        SizedBox(
          width: 220,
          child: DropdownButtonFormField<String>(
            initialValue: _province,
            decoration: const InputDecoration(
              labelText: 'Province',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: const [
              'All',
              'Bagmati',
              'Madhesh',
            ].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
            onChanged: (value) => setState(() => _province = value ?? 'All'),
          ),
        ),
        OutlinedButton.icon(
          onPressed: _resetFilters,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Reset'),
        ),
      ],
    );
  }

  void _resetFilters() {
    setState(() {
      _category = 'All';
      _province = 'All';
    });
  }
}

class _EmptyMarketplace extends StatelessWidget {
  final VoidCallback onReset;

  const _EmptyMarketplace({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded, color: AppColors.s6, size: 48),
          const SizedBox(height: 12),
          const Text(
            'No products match these filters',
            style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.s2),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try another province or category.',
            style: TextStyle(color: AppColors.s5),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onReset,
            child: const Text('Clear filters'),
          ),
        ],
      ),
    );
  }
}
