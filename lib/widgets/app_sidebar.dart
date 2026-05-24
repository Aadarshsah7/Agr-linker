import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import 'package:provider/provider.dart';

class SidebarItem {
  final IconData icon;
  final String label;
  final String route;
  final bool showBadge;
  SidebarItem({
    required this.icon,
    required this.label,
    required this.route,
    this.showBadge = false,
  });
}

class AppShell extends StatelessWidget {
  final Widget child;
  final List<SidebarItem> items;
  final String role;

  const AppShell({
    super.key,
    required this.child,
    required this.items,
    required this.role,
  });

  Widget _buildSidebar(BuildContext context, {bool inDrawer = false}) {
    final currentPath = GoRouterState.of(context).uri.path;

    return Container(
      color: AppColors.white,
      width: 230,
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            'FreshLink $role',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.g1,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView(
              children: items.map((item) {
                final isActive = _isActiveRoute(currentPath, item.route);
                return ListTile(
                  leading: Icon(
                    item.icon,
                    color: isActive ? AppColors.g2 : AppColors.s5,
                  ),
                  title: Text(
                    item.label,
                    style: TextStyle(
                      color: isActive ? AppColors.g2 : AppColors.s5,
                      fontWeight: isActive
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  trailing: _buildBadge(context, item),
                  onTap: () {
                    if (inDrawer) {
                      Navigator.of(context).pop();
                    }
                    context.go(item.route);
                  },
                );
              }).toList(),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.r1),
            title: const Text('Logout', style: TextStyle(color: AppColors.r1)),
            onTap: () {
              context.read<AuthProvider>().logout();
              context.go('/');
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  bool _isActiveRoute(String currentPath, String itemRoute) {
    if (currentPath == itemRoute) return true;
    return currentPath.startsWith('$itemRoute/');
  }

  Widget? _buildBadge(BuildContext context, SidebarItem item) {
    if (!item.showBadge) return null;
    final count = context.watch<CartProvider>().count;
    if (count == 0) return null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.g2,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      height: 60,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'Province: ${context.watch<AuthProvider>().province}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.g2,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    final currentPath = GoRouterState.of(context).uri.path;

    if (isMobile) {
      return Scaffold(
        drawer: Drawer(
          child: Builder(
            builder: (drawerContext) =>
                _buildSidebar(drawerContext, inDrawer: true),
          ),
        ),
        appBar: AppBar(
          backgroundColor: AppColors.white,
          iconTheme: const IconThemeData(color: AppColors.s1),
          title: Text(
            'FreshLink $role',
            style: const TextStyle(
              color: AppColors.g1,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  context.watch<AuthProvider>().province,
                  style: const TextStyle(
                    color: AppColors.g2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(child: child),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex(currentPath),
          selectedItemColor: AppColors.g2,
          unselectedItemColor: AppColors.s5,
          selectedFontSize: 10,
          unselectedFontSize: 10,
          showUnselectedLabels: true,
          onTap: (index) => context.go(items[index].route),
          items: items
              .map(
                (item) => BottomNavigationBarItem(
                  icon: _bottomIcon(context, item),
                  label: item.label,
                ),
              )
              .toList(),
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          SizedBox(width: 230, child: _buildSidebar(context)),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(context),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _selectedIndex(String currentPath) {
    final index = items.indexWhere(
      (item) => _isActiveRoute(currentPath, item.route),
    );
    return index == -1 ? 0 : index;
  }

  Widget _bottomIcon(BuildContext context, SidebarItem item) {
    final badge = _buildBadge(context, item);
    if (badge == null) return Icon(item.icon);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(item.icon),
        Positioned(right: -8, top: -6, child: badge),
      ],
    );
  }
}

// FARMER sidebar items:
final farmerItems = [
  SidebarItem(
    icon: Icons.dashboard_rounded,
    label: 'Dashboard',
    route: '/farmer',
  ),
  SidebarItem(
    icon: Icons.add_circle_rounded,
    label: 'Add Produce',
    route: '/farmer/add',
  ),
  SidebarItem(
    icon: Icons.inventory_2_rounded,
    label: 'My Listings',
    route: '/farmer/listings',
  ),
  SidebarItem(
    icon: Icons.account_balance_wallet_rounded,
    label: 'Earnings',
    route: '/farmer/earnings',
  ),
  SidebarItem(
    icon: Icons.person_rounded,
    label: 'Profile',
    route: '/farmer/profile',
  ),
  SidebarItem(
    icon: Icons.settings_rounded,
    label: 'Settings',
    route: '/farmer/settings',
  ),
];

// VENDOR sidebar items:
final vendorItems = [
  SidebarItem(
    icon: Icons.store_rounded,
    label: 'Marketplace',
    route: '/vendor',
  ),
  SidebarItem(
    icon: Icons.shopping_cart_rounded,
    label: 'Cart',
    route: '/vendor/cart',
    showBadge: true,
  ),
  SidebarItem(
    icon: Icons.receipt_long_rounded,
    label: 'Orders',
    route: '/vendor/orders',
  ),
  SidebarItem(
    icon: Icons.local_shipping_rounded,
    label: 'Tracking',
    route: '/vendor/tracking',
  ),
  SidebarItem(
    icon: Icons.person_rounded,
    label: 'Profile',
    route: '/vendor/profile',
  ),
  SidebarItem(
    icon: Icons.settings_rounded,
    label: 'Settings',
    route: '/vendor/settings',
  ),
];

// ADMIN sidebar items:
final adminItems = [
  SidebarItem(
    icon: Icons.analytics_rounded,
    label: 'Dashboard',
    route: '/admin',
  ),
  SidebarItem(
    icon: Icons.inventory_rounded,
    label: 'Inventory',
    route: '/admin/inventory',
  ),
  SidebarItem(
    icon: Icons.people_rounded,
    label: 'Users',
    route: '/admin/users',
  ),
  SidebarItem(
    icon: Icons.receipt_rounded,
    label: 'Orders',
    route: '/admin/orders',
  ),
  SidebarItem(
    icon: Icons.settings_rounded,
    label: 'Settings',
    route: '/admin/settings',
  ),
];
