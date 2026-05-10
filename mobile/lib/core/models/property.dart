/// Property listing model used across search, home feed, and detail screens.
enum ListingType { sale, rent }

enum PropertyType { apartment, villa, plot, commercial, pgHostel }

class Property {
  const Property({
    required this.id,
    required this.title,
    required this.address,
    required this.city,
    required this.priceInr,
    required this.bedrooms,
    required this.bathrooms,
    required this.areaSqft,
    required this.listingType,
    required this.propertyType,
    required this.imageUrls,
    required this.builderName,
    required this.builderId,
    this.reraNumber,
    this.description = '',
    this.amenities = const <String>[],
    this.trustStars = 0,
    this.isVerified = false,
    this.isFeatured = false,
  });

  final String id;
  final String title;
  final String address;
  final String city;
  final int priceInr;
  final int bedrooms;
  final int bathrooms;
  final int areaSqft;
  final ListingType listingType;
  final PropertyType propertyType;
  final List<String> imageUrls;
  final String builderName;
  final String builderId;
  final String? reraNumber;
  final String description;
  final List<String> amenities;
  final int trustStars; // 0..5 (5-star trust model)
  final bool isVerified; // RERA / IGR verified
  final bool isFeatured;

  String get configurationLabel {
    final String beds = bedrooms == 0 ? 'Studio' : '${bedrooms}BHK';
    return '$beds  -  $areaSqft sq ft';
  }
}
