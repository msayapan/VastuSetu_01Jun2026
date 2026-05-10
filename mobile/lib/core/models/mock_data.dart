import 'property.dart';

/// MOCK data for the scaffold. Replace with API calls once gateways are wired.
class MockData {
  const MockData._();

  // MOCK: hand-crafted listings used by Home + Detail until VSPropertyGateway
  // search endpoints are integrated.
  static const List<Property> properties = <Property>[
    Property(
      id: 'prop_001',
      title: 'Sunlit 3BHK in Koregaon Park',
      address: 'Lane 7, Koregaon Park',
      city: 'Pune, Maharashtra',
      priceInr: 18500000,
      bedrooms: 3,
      bathrooms: 3,
      areaSqft: 1620,
      listingType: ListingType.sale,
      propertyType: PropertyType.apartment,
      imageUrls: <String>[
        'https://images.unsplash.com/photo-1505691938895-1758d7feb511?w=1080',
        'https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=1080',
        'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=1080',
      ],
      builderName: 'Marvel Realtors',
      builderId: 'bld_marvel',
      reraNumber: 'P52100012345',
      description:
          'East-facing apartment with natural cross ventilation, modular '
          'kitchen, and a private balcony overlooking landscaped gardens. '
          'Walking distance to Osho Garden and the river-side promenade.',
      amenities: <String>[
        'Clubhouse',
        'Swimming pool',
        'Gym',
        'Children\'s play area',
        'Reserved parking',
        '24x7 security',
      ],
      trustStars: 5,
      isVerified: true,
      isFeatured: true,
    ),
    Property(
      id: 'prop_002',
      title: '2BHK near Hinjewadi IT Park',
      address: 'Phase 2, Hinjewadi',
      city: 'Pune, Maharashtra',
      priceInr: 9750000,
      bedrooms: 2,
      bathrooms: 2,
      areaSqft: 980,
      listingType: ListingType.sale,
      propertyType: PropertyType.apartment,
      imageUrls: <String>[
        'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=1080',
        'https://images.unsplash.com/photo-1494526585095-c41746248156?w=1080',
      ],
      builderName: 'Kolte Patil',
      builderId: 'bld_kp',
      reraNumber: 'P52100023456',
      description:
          'Compact, well-planned home for working professionals. Five '
          'minutes from Rajiv Gandhi Infotech Park. Ready possession.',
      amenities: <String>[
        'Power backup',
        'Lift',
        'Visitor parking',
        'Jogging track',
      ],
      trustStars: 4,
      isVerified: true,
    ),
    Property(
      id: 'prop_003',
      title: 'Spacious 4BHK Villa, ECC Whitefield',
      address: 'ECC Road, Whitefield',
      city: 'Bengaluru, Karnataka',
      priceInr: 42500000,
      bedrooms: 4,
      bathrooms: 4,
      areaSqft: 3200,
      listingType: ListingType.sale,
      propertyType: PropertyType.villa,
      imageUrls: <String>[
        'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=1080',
        'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=1080',
      ],
      builderName: 'Prestige Group',
      builderId: 'bld_prestige',
      reraNumber: 'PRM/KA/RERA/1251/309/PR/171014/000123',
      description:
          'Triple-story villa with a private garden, servant quarters, '
          'and a covered car porch for two vehicles.',
      amenities: <String>[
        'Private garden',
        'Servant quarters',
        'Solar water heater',
        'Smart home wiring',
      ],
      trustStars: 5,
      isVerified: true,
      isFeatured: true,
    ),
    Property(
      id: 'prop_004',
      title: '1BHK on rent, Bandra West',
      address: 'Linking Road, Bandra West',
      city: 'Mumbai, Maharashtra',
      priceInr: 65000,
      bedrooms: 1,
      bathrooms: 1,
      areaSqft: 540,
      listingType: ListingType.rent,
      propertyType: PropertyType.apartment,
      imageUrls: <String>[
        'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=1080',
      ],
      builderName: 'Independent owner',
      builderId: 'bld_indie_001',
      description:
          'Furnished apartment a short walk from Bandstand. Suitable for '
          'a single working professional or couple.',
      amenities: <String>['Furnished', 'Wifi-ready', 'Lift'],
      trustStars: 3,
    ),
    Property(
      id: 'prop_005',
      title: 'Premium 3BHK at DLF Camellias',
      address: 'Golf Course Road, Sector 42',
      city: 'Gurugram, Haryana',
      priceInr: 86000000,
      bedrooms: 3,
      bathrooms: 4,
      areaSqft: 2750,
      listingType: ListingType.sale,
      propertyType: PropertyType.apartment,
      imageUrls: <String>[
        'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?w=1080',
        'https://images.unsplash.com/photo-1600585154526-990dced4db0d?w=1080',
      ],
      builderName: 'DLF',
      builderId: 'bld_dlf',
      reraNumber: 'GGM/123/2017/45',
      description:
          'High-floor unit with panoramic views of the Aravalli range. '
          'Concierge, valet parking, and member-only clubhouse access.',
      amenities: <String>[
        'Concierge',
        'Valet parking',
        'Wine cellar',
        'Spa',
        'Helipad access',
      ],
      trustStars: 5,
      isVerified: true,
      isFeatured: true,
    ),
  ];

  static Property byId(String id) {
    return properties.firstWhere(
      (Property p) => p.id == id,
      orElse: () => properties.first,
    );
  }

  // MOCK: search-suggestion chips for the home feed.
  static const List<String> trendingSearches = <String>[
    '3BHK in Pune',
    'Plots in Bengaluru',
    'Rent under Rs.50,000',
    'RERA verified',
    'Villas in Lonavala',
    'Near metro',
  ];

  // MOCK: cities for the location picker.
  static const List<String> popularCities = <String>[
    'Mumbai',
    'Pune',
    'Bengaluru',
    'Hyderabad',
    'Delhi NCR',
    'Chennai',
    'Kolkata',
    'Ahmedabad',
  ];
}
