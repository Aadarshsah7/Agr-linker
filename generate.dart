import 'dart:io';

void main() {
  final files = [
    "lib/screens/landing/landing_screen.dart",
    "lib/screens/auth/login_screen.dart",
    "lib/screens/auth/register_screen.dart",
    "lib/screens/auth/forgot_password_screen.dart",
    "lib/screens/farmer/farmer_dashboard.dart",
    "lib/screens/farmer/farmer_add_produce.dart",
    "lib/screens/farmer/farmer_listings.dart",
    "lib/screens/farmer/farmer_earnings.dart",
    "lib/screens/farmer/farmer_profile.dart",
    "lib/screens/farmer/farmer_settings.dart",
    "lib/screens/vendor/vendor_marketplace.dart",
    "lib/screens/vendor/vendor_product_detail.dart",
    "lib/screens/vendor/vendor_cart.dart",
    "lib/screens/vendor/vendor_orders.dart",
    "lib/screens/vendor/vendor_tracking.dart",
    "lib/screens/vendor/vendor_profile.dart",
    "lib/screens/vendor/vendor_settings.dart",
    "lib/screens/admin/admin_dashboard.dart",
    "lib/screens/admin/admin_inventory.dart",
    "lib/screens/admin/admin_users.dart",
    "lib/screens/admin/admin_orders.dart",
    "lib/screens/admin/admin_settings.dart"
  ];

  for (var filePath in files) {
    final file = File(filePath);
    file.parent.createSync(recursive: true);
    
    final fileName = file.uri.pathSegments.last;
    final className = fileName.replaceAll('.dart', '').split('_').map((word) => word[0].toUpperCase() + word.substring(1)).join('');
    
    String content;
    if (className == "VendorProductDetail") {
        content = "import 'package:flutter/material.dart';\nclass $className extends StatelessWidget { final String productId; const $className({Key? key, required this.productId}) : super(key: key); @override Widget build(BuildContext context) { return const Scaffold(body: Center(child: Text('$className'))); } }";
    } else if (className == "VendorTracking") {
        content = "import 'package:flutter/material.dart';\nclass $className extends StatelessWidget { final String orderId; const $className({Key? key, required this.orderId}) : super(key: key); @override Widget build(BuildContext context) { return const Scaffold(body: Center(child: Text('$className'))); } }";
    } else {
        content = "import 'package:flutter/material.dart';\nclass $className extends StatelessWidget { const $className({Key? key}) : super(key: key); @override Widget build(BuildContext context) { return const Scaffold(body: Center(child: Text('$className'))); } }";
    }
    
    file.writeAsStringSync(content);
  }
}
