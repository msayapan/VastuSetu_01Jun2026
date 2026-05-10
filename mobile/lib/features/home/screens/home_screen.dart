import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/models/mock_data.dart';
import '../../../core/models/property.dart';
import '../../../shared/widgets/property_card.dart';

/// Home tab — featured listings + quick actions. Bottom nav switches between
/// Home, Search, Saved, Profile.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tabIndex,
          children: const <Widget>[
            _HomeTab(),
            _SearchTab(),
            _SavedTab(),
            _ProfileTab(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (int i) => setState(() => _tabIndex = i),
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search_outlined), activeIcon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark_outline), activeIcon: Icon(Icons.bookmark), label: 'Saved'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Home tab — hero greeting + featured listings
// ─────────────────────────────────────────────────────────
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final List<Property> featured = mockProperties.take(4).toList();

    return CustomScrollView(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(VsSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Hi there',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: VsColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Find your next home,\nverified and trusted.',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: VsColors.charcoal,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                ),
                const SizedBox(height: VsSpacing.lg),
                _SearchInput(),
                const SizedBox(height: VsSpacing.lg),
                const _QuickActions(),
                const SizedBox(height: VsSpacing.xl),
                Text(
                  'Featured RERA-verified',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: VsColors.charcoal,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: VsSpacing.sm),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (BuildContext context, int i) => Padding(
              padding: const EdgeInsets.fromLTRB(
                VsSpacing.lg,
                0,
                VsSpacing.lg,
                VsSpacing.md,
              ),
              child: PropertyCard(
                property: featured[i],
                onTap: () => context.go(VsRoutes.propertyDetail.replaceFirst(':id', featured[i].propertyId)),
              ),
            ),
            childCount: featured.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: VsSpacing.xl)),
      ],
    );
  }
}

class _SearchInput extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go(VsRoutes.search),
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: VsSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: VsRadius.md,
          border: Border.all(color: VsColors.border),
        ),
        child: const Row(
          children: <Widget>[
            Icon(Icons.search, color: VsColors.textMuted),
            SizedBox(width: VsSpacing.sm),
            Expanded(
              child: Text(
                'Search city, locality, or builder',
                style: TextStyle(color: VsColors.textMuted, fontSize: 15),
              ),
            ),
            Icon(Icons.tune, color: VsColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _ActionCard(
            icon: Icons.add_home_outlined,
            label: 'List a property',
            onTap: () => context.go(VsRoutes.sell),
          ),
        ),
        const SizedBox(width: VsSpacing.md),
        Expanded(
          child: _ActionCard(
            icon: Icons.support_agent_outlined,
            label: 'Get help',
            onTap: () => context.go(VsRoutes.support),
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: VsRadius.md,
      child: Container(
        height: 80,
        padding: const EdgeInsets.all(VsSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: VsRadius.md,
          border: Border.all(color: VsColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, color: VsColors.primary, size: 24),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// Lightweight tab placeholders — real screens are reachable via main routes
class _SearchTab extends StatelessWidget {
  const _SearchTab();
  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Tap to open search', style: TextStyle(color: VsColors.textMuted)));
}

class _SavedTab extends StatelessWidget {
  const _SavedTab();
  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Saved properties (Phase 5)', style: TextStyle(color: VsColors.textMuted)));
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();
  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('Profile (Phase 5)', style: TextStyle(color: VsColors.textMuted)));
}
