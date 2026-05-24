import 'package:flutter/material.dart';
import '../../widgets/app_sidebar.dart';

class AdminShell extends StatelessWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AppShell(items: adminItems, role: 'Admin', child: child);
  }
}
