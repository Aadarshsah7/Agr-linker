import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/toast_widget.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _shopController = TextEditingController();
  final _esewaController = TextEditingController();
  final _phoneController = TextEditingController();
  String _selectedProvince = 'Bagmati';

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser!;
    _nameController.text = user['name'] ?? '';
    _shopController.text = user['shop'] ?? '';
    _esewaController.text = user['esewa'] ?? '';
    _phoneController.text = user['phone'] ?? '';
    _selectedProvince = user['province'] ?? 'Bagmati';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shopController.dispose();
    _esewaController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameController.text.trim().isEmpty ||
        _shopController.text.trim().isEmpty) {
      ToastService.show(
        context,
        'Name and farm/shop name are required.',
        isError: true,
      );
      return;
    }

    context.read<AuthProvider>().updateProfile({
      'name': _nameController.text.trim(),
      'shop': _shopController.text.trim(),
      'esewa': _esewaController.text.trim(),
      'province': _selectedProvince,
    });
    ToastService.show(context, 'Profile updated successfully');
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;
    final name = (user['name'] as String?) ?? 'User';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'My Profile',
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
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.g1,
                    child: Text(
                      name[0].toUpperCase(),
                      style: const TextStyle(fontSize: 32, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    user['role'].toUpperCase(),
                    style: const TextStyle(color: AppColors.g2),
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _phoneController,
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Phone (Locked)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedProvince,
                    decoration: const InputDecoration(
                      labelText: 'Province',
                      border: OutlineInputBorder(),
                    ),
                    items: ['Bagmati', 'Madhesh']
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedProvince = v!),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _shopController,
                    decoration: const InputDecoration(
                      labelText: 'Farm/Shop Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _esewaController,
                    decoration: const InputDecoration(
                      labelText: 'eSewa Number',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _save,
                    child: const Text('Save Changes'),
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
