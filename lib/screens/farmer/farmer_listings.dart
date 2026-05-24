import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/toast_widget.dart';

class FarmerListings extends StatelessWidget {
  const FarmerListings({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;
    final products = context
        .watch<ProductProvider>()
        .products
        .where((p) => p['farmerId'] == user['id'])
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'My Listings',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.s1,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => context.go('/farmer/add'),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Produce'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: products.isEmpty
                ? const _EmptyListings()
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final maxExtent = width < 520 ? width : 320.0;
                      return GridView.builder(
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: maxExtent,
                          childAspectRatio: width < 520 ? 0.92 : 0.86,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return _ListingCard(
                            product: product,
                            onEdit: () => _showEditDialog(context, product),
                            onDelete: () => _confirmDelete(context, product),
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

  Future<void> _confirmDelete(
    BuildContext context,
    Map<String, dynamic> product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete listing?'),
        content: Text('Remove ${product['name']} from the marketplace?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.r1),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!context.mounted || confirmed != true) return;
    context.read<ProductProvider>().deleteProduct(product['id']);
    ToastService.show(context, '${product['name']} deleted');
  }

  Future<void> _showEditDialog(
    BuildContext context,
    Map<String, dynamic> product,
  ) {
    final nameController = TextEditingController(text: product['name']);
    final stockController = TextEditingController(text: '${product['stock']}');
    final priceController = TextEditingController(
      text: '${product['pricePerKg']}',
    );
    final descriptionController = TextEditingController(
      text: product['description'] ?? '',
    );
    var status = product['status'] as String? ?? 'Available';

    return showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Edit listing'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Product Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: stockController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Stock (kg)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: priceController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Price / kg',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    items: const ['Available', 'Low Stock', 'Out of Stock']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => status = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final stock = double.tryParse(stockController.text);
                final price = double.tryParse(priceController.text);
                if (nameController.text.trim().isEmpty ||
                    stock == null ||
                    price == null ||
                    stock < 0 ||
                    price <= 0) {
                  ToastService.show(
                    dialogContext,
                    'Enter a valid name, stock, and price.',
                    isError: true,
                  );
                  return;
                }

                context.read<ProductProvider>().updateProduct({
                  ...product,
                  'name': nameController.text.trim(),
                  'stock': stock,
                  'pricePerKg': price,
                  'status': status,
                  'description': descriptionController.text.trim(),
                });
                Navigator.of(dialogContext).pop();
                ToastService.show(context, 'Listing updated');
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      nameController.dispose();
      stockController.dispose();
      priceController.dispose();
      descriptionController.dispose();
    });
  }
}

class _ListingCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ListingCard({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(product['emoji'], style: const TextStyle(fontSize: 32)),
                StatusBadge(status: product['status']),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              product['name'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              'Rs.${product['pricePerKg']}/kg',
              style: const TextStyle(
                color: AppColors.g2,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Stock: ${product['stock']} kg',
              style: const TextStyle(color: AppColors.s5, fontSize: 12),
            ),
            Text(
              'Grade: ${product['grade']}',
              style: const TextStyle(color: AppColors.s5, fontSize: 12),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_rounded, size: 16),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Delete listing',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  color: AppColors.r1,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyListings extends StatelessWidget {
  const _EmptyListings();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.inventory_2_outlined, color: AppColors.s6, size: 48),
          const SizedBox(height: 12),
          const Text(
            'No produce listed yet',
            style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.s2),
          ),
          const SizedBox(height: 8),
          const Text(
            'Publish your first listing to appear in the marketplace.',
            style: TextStyle(color: AppColors.s5),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => context.go('/farmer/add'),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add Produce'),
          ),
        ],
      ),
    );
  }
}
