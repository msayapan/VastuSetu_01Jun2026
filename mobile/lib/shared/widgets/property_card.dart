import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/models/property.dart';
import '../extensions/context_extensions.dart';

/// Reusable property card. Shows hero image, price, configuration, and
/// trust + verification badges.
class PropertyCard extends StatelessWidget {
  const PropertyCard({
    required this.property,
    required this.onTap,
    this.heroPrefix = 'feed',
    super.key,
  });

  final Property property;
  final VoidCallback onTap;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: VsRadius.lg,
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: VsColors.surface,
            borderRadius: VsRadius.lg,
            border: Border.all(color: VsColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _heroImage(),
              Padding(
                padding: const EdgeInsets.all(VsSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            VsFormat.priceShort(property.priceInr) +
                                (property.listingType == ListingType.rent
                                    ? ' / month'
                                    : ''),
                            style: context.textTheme.titleMedium?.copyWith(
                              color: VsColors.charcoal,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        _trustBadge(context),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      property.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${property.address}, ${property.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: VsColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        _meta(context, Icons.bed_outlined,
                            property.bedrooms == 0
                                ? 'Studio'
                                : '${property.bedrooms} BHK'),
                        const SizedBox(width: 14),
                        _meta(context, Icons.bathtub_outlined,
                            '${property.bathrooms} Bath'),
                        const SizedBox(width: 14),
                        _meta(context, Icons.square_foot,
                            '${property.areaSqft} sqft'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroImage() {
    return Stack(
      children: <Widget>[
        Hero(
          tag: '$heroPrefix-${property.id}',
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: CachedNetworkImage(
              imageUrl: property.imageUrls.first,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                color: VsColors.border,
              ),
              errorWidget: (_, __, ___) => Container(
                color: VsColors.border,
                child: const Icon(
                  Icons.image_outlined,
                  color: VsColors.textMuted,
                  size: 32,
                ),
              ),
            ),
          ),
        ),
        if (property.isVerified)
          Positioned(
            top: 12,
            left: 12,
            child: _chip(
              icon: Icons.verified,
              label: 'RERA verified',
              background: Colors.white,
              foreground: VsColors.success,
            ),
          ),
        if (property.isFeatured)
          Positioned(
            top: 12,
            right: 12,
            child: _chip(
              icon: Icons.star_rounded,
              label: 'Featured',
              background: VsColors.accent,
              foreground: VsColors.charcoal,
            ),
          ),
      ],
    );
  }

  Widget _meta(BuildContext context, IconData icon, String label) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: VsColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: context.textTheme.bodySmall?.copyWith(
            color: VsColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _trustBadge(BuildContext context) {
    if (property.trustStars <= 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: VsColors.charcoal,
        borderRadius: VsRadius.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.star_rounded, size: 14, color: VsColors.accent),
          const SizedBox(width: 2),
          Text(
            property.trustStars.toString(),
            style: context.textTheme.labelSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required IconData icon,
    required String label,
    required Color background,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: VsRadius.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
