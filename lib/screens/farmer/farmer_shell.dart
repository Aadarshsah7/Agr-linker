import 'package:flutter/material.dart';
import '../../widgets/app_sidebar.dart';

class FarmerShell extends StatelessWidget {
  final Widget child;
  const FarmerShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AppShell(items: farmerItems, role: 'Farmer', child: child);
  }
}
