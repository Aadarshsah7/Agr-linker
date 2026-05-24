import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../screens/landing/landing_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';

// Farmer
import '../screens/farmer/farmer_shell.dart';
import '../screens/farmer/farmer_dashboard.dart';
import '../screens/farmer/farmer_add_produce.dart';
import '../screens/farmer/farmer_listings.dart';
import '../screens/farmer/farmer_earnings.dart';
import '../screens/farmer/farmer_profile.dart';
import '../screens/farmer/farmer_settings.dart';

// Vendor
import '../screens/vendor/vendor_shell.dart';
import '../screens/vendor/vendor_marketplace.dart';
import '../screens/vendor/vendor_product_detail.dart';
import '../screens/vendor/vendor_cart.dart';
import '../screens/vendor/vendor_orders.dart';
import '../screens/vendor/vendor_tracking.dart';
import '../screens/vendor/vendor_profile.dart';
import '../screens/vendor/vendor_settings.dart';

// Admin
import '../screens/admin/admin_shell.dart';
import '../screens/admin/admin_dashboard.dart';
import '../screens/admin/admin_inventory.dart';
import '../screens/admin/admin_users.dart';
import '../screens/admin/admin_orders.dart';
import '../screens/admin/admin_settings.dart';

final router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final auth = context.read<AuthProvider>();
    final loggedIn = auth.isLoggedIn;
    final path = state.uri.path;
    final atAuth = path.startsWith('/auth');
    final atLanding = path == '/';
    final rolePrefix = '/${auth.role}';
    final rolePath =
        path.startsWith('/farmer') ||
        path.startsWith('/vendor') ||
        path.startsWith('/admin');

    if (!loggedIn && !atAuth && !atLanding) return '/';
    if (loggedIn && (atAuth || atLanding)) {
      return rolePrefix;
    }
    if (loggedIn && rolePath && !path.startsWith(rolePrefix)) return rolePrefix;
    return null;
  },
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.route_outlined, size: 48),
          const SizedBox(height: 12),
          Text(
            'Page not found',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              final auth = context.read<AuthProvider>();
              context.go(auth.isLoggedIn ? '/${auth.role}' : '/');
            },
            child: const Text('Go Home'),
          ),
        ],
      ),
    ),
  ),
  routes: [
    GoRoute(path: '/', builder: (context, state) => const LandingScreen()),
    GoRoute(
      path: '/auth/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/auth/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/auth/forgot',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),

    // Farmer routes
    ShellRoute(
      builder: (context, state, child) => FarmerShell(child: child),
      routes: [
        GoRoute(
          path: '/farmer',
          builder: (context, state) => const FarmerDashboard(),
        ),
        GoRoute(
          path: '/farmer/add',
          builder: (context, state) => const FarmerAddProduce(),
        ),
        GoRoute(
          path: '/farmer/listings',
          builder: (context, state) => const FarmerListings(),
        ),
        GoRoute(
          path: '/farmer/earnings',
          builder: (context, state) => const FarmerEarnings(),
        ),
        GoRoute(
          path: '/farmer/profile',
          builder: (context, state) => const FarmerProfile(),
        ),
        GoRoute(
          path: '/farmer/settings',
          builder: (context, state) => const FarmerSettings(),
        ),
      ],
    ),

    // Vendor routes
    ShellRoute(
      builder: (context, state, child) => VendorShell(child: child),
      routes: [
        GoRoute(
          path: '/vendor',
          builder: (context, state) => const VendorMarketplace(),
        ),
        GoRoute(
          path: '/vendor/product/:id',
          builder: (context, state) =>
              VendorProductDetail(productId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/vendor/cart',
          builder: (context, state) => const VendorCart(),
        ),
        GoRoute(
          path: '/vendor/orders',
          builder: (context, state) => const VendorOrders(),
        ),
        GoRoute(
          path: '/vendor/tracking',
          builder: (context, state) => const VendorTracking(),
        ),
        GoRoute(
          path: '/vendor/tracking/:id',
          builder: (context, state) =>
              VendorTracking(orderId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/vendor/profile',
          builder: (context, state) => const VendorProfile(),
        ),
        GoRoute(
          path: '/vendor/settings',
          builder: (context, state) => const VendorSettings(),
        ),
      ],
    ),

    // Admin routes
    ShellRoute(
      builder: (context, state, child) => AdminShell(child: child),
      routes: [
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminDashboard(),
        ),
        GoRoute(
          path: '/admin/inventory',
          builder: (context, state) => const AdminInventory(),
        ),
        GoRoute(
          path: '/admin/users',
          builder: (context, state) => const AdminUsers(),
        ),
        GoRoute(
          path: '/admin/orders',
          builder: (context, state) => const AdminOrders(),
        ),
        GoRoute(
          path: '/admin/settings',
          builder: (context, state) => const AdminSettings(),
        ),
      ],
    ),
  ],
);
