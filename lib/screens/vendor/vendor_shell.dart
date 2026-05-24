import 'package:flutter/material.dart';
import '../../widgets/app_sidebar.dart';

class VendorShell extends StatelessWidget {
  final Widget child;
  const VendorShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AppShell(items: vendorItems, role: 'Vendor', child: child);
  }
}
