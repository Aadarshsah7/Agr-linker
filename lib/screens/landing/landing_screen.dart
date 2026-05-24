import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';
import '../../widgets/responsive_grid.dart';
import '../../widgets/responsive_layout.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildNavbar(context),
            _buildHero(context),
            _buildStatsStrip(context),
            _buildRoleCards(context),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildNavbar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: AppColors.dark,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.g2,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('🌿', style: TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              const Text(
                'FreshLink',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Row(
            children: [
              TextButton(
                onPressed: () => context.go('/auth/login'),
                child: const Text(
                  'Sign In',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () => context.go('/auth/login'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.g2),
                child: const Text('Get Started'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: ResponsiveLayout(
        mobile: Column(children: _buildHeroContents(context, isMobile: true)),
        tablet: Column(children: _buildHeroContents(context, isMobile: true)),
        desktop: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _buildHeroContents(context, isMobile: false),
              ),
            ),
            const SizedBox(width: 40),
            Expanded(child: _buildHeroImageCard()),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildHeroContents(
    BuildContext context, {
    required bool isMobile,
  }) {
    return [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.g2.withAlpha(51),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          '🚀 AGRI-TECH SUPPLY CHAIN',
          style: TextStyle(
            color: AppColors.g2,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
      const SizedBox(height: 24),
      Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'Farm Fresh.\nFast Delivered.\n'),
            TextSpan(
              text: 'Fair Priced.',
              style: TextStyle(color: AppColors.g2),
            ),
          ],
        ),
        style: TextStyle(
          color: Colors.white,
          fontSize: isMobile ? 40 : 52,
          fontWeight: FontWeight.w900,
          height: 1.2,
        ),
        textAlign: isMobile ? TextAlign.center : TextAlign.left,
      ),
      const SizedBox(height: 24),
      const Text(
        'Connecting farmers directly with vendors through smart cold storage hubs. Eliminating middlemen and prioritizing same-province inventory.',
        style: TextStyle(color: AppColors.s6, fontSize: 16, height: 1.5),
        textAlign: TextAlign.left,
      ),
      const SizedBox(height: 32),
      Row(
        mainAxisAlignment: isMobile
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          ElevatedButton(
            onPressed: () => context.go('/auth/login'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            child: const Text('Get Started Free'),
          ),
        ],
      ),
      if (isMobile) ...[const SizedBox(height: 40), _buildHeroImageCard()],
    ];
  }

  Widget _buildHeroImageCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(10),
        border: Border.all(color: Colors.white.withAlpha(25)),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('4+', 'Farmers'),
              _buildStatItem('2+', 'Vendors'),
              _buildStatItem('8+', 'Products'),
            ],
          ),
          const SizedBox(height: 40),
          _buildFlowDiagram(),
        ],
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.s5, fontSize: 14)),
      ],
    );
  }

  Widget _buildFlowDiagram() {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildFlowIcon('👨‍🌾', 'Farmer'),
          const SizedBox(width: 12),
          const Icon(Icons.arrow_forward, color: AppColors.s6),
          const SizedBox(width: 12),
          _buildFlowIcon('🏢', 'Hub'),
          const SizedBox(width: 12),
          const Icon(Icons.arrow_forward, color: AppColors.s6),
          const SizedBox(width: 12),
          _buildFlowIcon('❄️', 'Cold Storage'),
          const SizedBox(width: 12),
          const Icon(Icons.arrow_forward, color: AppColors.s6),
          const SizedBox(width: 12),
          _buildFlowIcon('🏪', 'Vendor'),
        ],
      ),
    );
  }

  Widget _buildFlowIcon(String emoji, String label) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.g2.withAlpha(51),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 24)),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: AppColors.s6, fontSize: 12)),
      ],
    );
  }

  Widget _buildStatsStrip(BuildContext context) {
    return Container(
      color: AppColors.g1,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: const Wrap(
        alignment: WrapAlignment.spaceEvenly,
        runSpacing: 24,
        spacing: 24,
        children: [
          _StripStat(icon: Icons.timer, title: '12 hrs', subtitle: 'Delivery'),
          _StripStat(
            icon: Icons.map,
            title: '2 Provinces',
            subtitle: 'Covered',
          ),
          _StripStat(icon: Icons.business, title: '4 Hubs', subtitle: 'Active'),
          _StripStat(
            icon: Icons.money_off,
            title: 'Rs.0',
            subtitle: 'Commission',
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCards(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
      color: AppColors.s9,
      child: const ResponsiveGrid(
        minItemWidth: 260,
        children: [
          _RoleCard(
            emoji: '🌾',
            title: 'For Farmers',
            features: [
              'Direct access to vendors',
              'Fair pricing',
              'Guaranteed payment',
            ],
          ),
          _RoleCard(
            emoji: '🏪',
            title: 'For Vendors',
            features: [
              'Fresh quality produce',
              'Same-day delivery',
              'Reliable tracking',
            ],
          ),
          _RoleCard(
            emoji: '⚙️',
            title: 'Admin',
            features: [
              'Inventory oversight',
              'Order management',
              'Analytics dashboard',
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: AppColors.s1,
      child: const Center(
        child: Text(
          '© 2026 FreshLink Nepal. Hackathon Prototype.',
          style: TextStyle(color: AppColors.s6),
        ),
      ),
    );
  }
}

class _StripStat extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _StripStat({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.gpp, fontSize: 12),
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String emoji;
  final String title;
  final List<String> features;

  const _RoleCard({
    required this.emoji,
    required this.title,
    required this.features,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.s1,
              ),
            ),
            const SizedBox(height: 16),
            ...features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.g2,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(f, style: const TextStyle(color: AppColors.s5)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
