import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/models/mock_data.dart';
import '../../../core/models/property.dart';

class PropertyDetailScreen extends ConsumerWidget {
  const PropertyDetailScreen({super.key, required this.propertyId});

  final String propertyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Property? property = mockProperties.where((Property p) => p.propertyId == propertyId).firstOrNull;

    if (property == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Property')),
        body: const Center(
          child: Text('Property not found.', style: TextStyle(color: VsColors.textMuted)),
        ),
      );
    }

    final NumberFormat priceFormat = NumberFormat.compactCurrency(locale: 'en_IN', symbol: '₹');

    return Scaffold(
      body: CustomScrollView(
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: VsColors.background,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (property.coverPhotoUrl != null)
                    Image.network(property.coverPhotoUrl!, fit: BoxFit.cover, errorBuilder: _photoFallback),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[Colors.black54, Colors.transparent],
                        stops: <double>[0.0, 0.4],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(VsSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _RERABadge(rera: property.rera),
                  const SizedBox(height: VsSpacing.md),
                  Text(
                    property.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: VsColors.charcoal,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                  ),
                  const SizedBox(height: VsSpacing.xs),
                  Row(
                    children: <Widget>[
                      const Icon(Icons.location_on_outlined, size: 16, color: VsColors.textMuted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${property.address.locality}, ${property.address.city}',
                          style: const TextStyle(color: VsColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: VsSpacing.md),
                  Text(
                    priceFormat.format(property.price),
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: VsColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: VsSpacing.lg),
                  _StatsRow(property: property),
                  const SizedBox(height: VsSpacing.lg),
                  const _SectionHeading(text: 'Overview'),
                  const SizedBox(height: VsSpacing.sm),
                  Text(
                    property.description,
                    style: const TextStyle(height: 1.5, color: VsColors.textPrimary),
                  ),
                  const SizedBox(height: VsSpacing.lg),
                  if (property.amenities.isNotEmpty) ...<Widget>[
                    const _SectionHeading(text: 'Amenities'),
                    const SizedBox(height: VsSpacing.sm),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: property.amenities
                          .map((String a) => Chip(label: Text(a)))
                          .toList(),
                    ),
                    const SizedBox(height: VsSpacing.lg),
                  ],
                  const _SectionHeading(text: 'RERA compliance'),
                  const SizedBox(height: VsSpacing.sm),
                  _RERADetails(rera: property.rera),
                  const SizedBox(height: 96), // padding for floating CTA bar
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _ContactBar(),
    );
  }

  Widget _photoFallback(BuildContext context, Object error, StackTrace? stack) {
    return Container(
      color: VsColors.charcoal,
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.property});
  final Property property;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: VsSpacing.md, horizontal: VsSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: VsRadius.md,
        border: Border.all(color: VsColors.border),
      ),
      child: Row(
        children: <Widget>[
          if (property.bedrooms != null && property.bedrooms! > 0)
            Expanded(child: _StatTile(icon: Icons.bed_outlined, label: '${property.bedrooms} BHK')),
          if (property.bathrooms != null)
            Expanded(child: _StatTile(icon: Icons.bathtub_outlined, label: '${property.bathrooms} bath')),
          if (property.areaSqft != null)
            Expanded(child: _StatTile(icon: Icons.square_foot_outlined, label: '${property.areaSqft} sqft')),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Icon(icon, color: VsColors.primary, size: 22),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: VsColors.textSecondary)),
      ],
    );
  }
}

class _RERABadge extends StatelessWidget {
  const _RERABadge({required this.rera});
  final ReraInfo? rera;

  @override
  Widget build(BuildContext context) {
    if (rera == null) return const SizedBox.shrink();
    final bool registered = rera!.status == 'REGISTERED';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: registered ? const Color(0x142E7D5B) : const Color(0x14E08E0B),
        borderRadius: VsRadius.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            registered ? Icons.verified_outlined : Icons.warning_amber_outlined,
            size: 14,
            color: registered ? VsColors.success : VsColors.warning,
          ),
          const SizedBox(width: 4),
          Text(
            registered ? 'RERA verified' : 'RERA: ${rera!.status}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: registered ? VsColors.success : VsColors.warning,
            ),
          ),
        ],
      ),
    );
  }
}

class _RERADetails extends StatelessWidget {
  const _RERADetails({required this.rera});
  final ReraInfo? rera;

  @override
  Widget build(BuildContext context) {
    if (rera == null) {
      return const Text('Not available.', style: TextStyle(color: VsColors.textMuted));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (rera!.reraId != null) _row('RERA ID', rera!.reraId!),
        _row('Status', rera!.status),
        if (rera!.state != null) _row('State', rera!.state!),
        if (rera!.lastCheckedAt != null) _row('Last verified', rera!.lastCheckedAt!),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: VsColors.textMuted, fontSize: 13)),
          ),
          Expanded(child: Text(value, style: const TextStyle(color: VsColors.textPrimary, fontSize: 13))),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: VsColors.charcoal,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      );
}

class _ContactBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        VsSpacing.lg,
        VsSpacing.md,
        VsSpacing.lg,
        VsSpacing.md + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: VsColors.border)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Phase 5: visit booking flow')),
                );
              },
              icon: const Icon(Icons.calendar_today_outlined),
              label: const Text('Visit'),
            ),
          ),
          const SizedBox(width: VsSpacing.sm),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Phase 5: contact seller flow')),
                );
              },
              icon: const Icon(Icons.phone_outlined),
              label: const Text('Contact'),
            ),
          ),
        ],
      ),
    );
  }
}
