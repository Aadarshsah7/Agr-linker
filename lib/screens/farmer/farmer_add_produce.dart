import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/toast_widget.dart';
import '../../data/mock_db.dart';
import '../../theme/app_colors.dart';

class FarmerAddProduce extends StatefulWidget {
  const FarmerAddProduce({super.key});

  @override
  State<FarmerAddProduce> createState() => _FarmerAddProduceState();
}

class _FarmerAddProduceState extends State<FarmerAddProduce> {
  final _nameController = TextEditingController();
  final _qtyController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();

  String _selectedCategory = MockDB.categories[1]; // default non-All
  String _selectedGrade = 'A';
  String _selectedFreshness = '2 days';

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add New Produce',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.s1,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Product Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: MockDB.categories
                        .skip(1)
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v!),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _qtyController,
                          decoration: const InputDecoration(
                            labelText: 'Quantity (kg)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _priceController,
                          decoration: const InputDecoration(
                            labelText: 'Price per kg (Rs)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedGrade,
                          decoration: const InputDecoration(
                            labelText: 'Grade',
                            border: OutlineInputBorder(),
                          ),
                          items: ['A+', 'A', 'B+', 'B']
                              .map(
                                (g) =>
                                    DropdownMenuItem(value: g, child: Text(g)),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _selectedGrade = v!),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedFreshness,
                          decoration: const InputDecoration(
                            labelText: 'Freshness',
                            border: OutlineInputBorder(),
                          ),
                          items:
                              [
                                    '1 day',
                                    '2 days',
                                    '3 days',
                                    '5 days',
                                    '7 days',
                                    '14 days',
                                  ]
                                  .map(
                                    (f) => DropdownMenuItem(
                                      value: f,
                                      child: Text(f),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedFreshness = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _descController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      final name = _nameController.text.trim();
                      final price = double.tryParse(_priceController.text);
                      final stock = double.tryParse(_qtyController.text);

                      if (name.isEmpty ||
                          price == null ||
                          stock == null ||
                          price <= 0 ||
                          stock <= 0) {
                        ToastService.show(
                          context,
                          'Enter a valid product name, quantity, and price.',
                          isError: true,
                        );
                        return;
                      }

                      final product = {
                        'id': 'p${MockDB.products.length + 1}',
                        'name': name,
                        'emoji': '🌱',
                        'category': _selectedCategory,
                        'province': user['province'],
                        'district': user['district'],
                        'farmer': user['name'],
                        'farmerId': user['id'],
                        'hub': user['hub'],
                        'pricePerKg': price,
                        'stock': stock,
                        'unit': 'kg',
                        'grade': _selectedGrade,
                        'freshness': _selectedFreshness,
                        'delivery': {
                          'Bagmati': '6–8 hrs',
                          'Madhesh': '10–12 hrs',
                        },
                        'status': stock <= 50 ? 'Low Stock' : 'Available',
                        'listed': DateTime.now().toIso8601String().substring(
                          0,
                          10,
                        ),
                        'description': _descController.text.trim(),
                      };
                      context.read<ProductProvider>().addProduct(product);
                      ToastService.show(context, 'Produce added successfully!');
                      context.go('/farmer/listings');
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Publish Listing'),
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
