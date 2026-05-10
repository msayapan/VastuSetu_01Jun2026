/// Customer user profile. Mirrors fields on VSUsersTbl + VSUserProfilesTbl
/// that the mobile app reads.
enum SubscriptionTier { buyerFree, sellerPremium, proAgent }

class User {
  const User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.tier,
    this.avatarUrl,
    this.kycVerified = false,
    this.city,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final SubscriptionTier tier;
  final String? avatarUrl;
  final bool kycVerified;
  final String? city;

  String get firstName {
    final List<String> parts = fullName.trim().split(' ');
    return parts.isEmpty ? fullName : parts.first;
  }

  String get tierLabel {
    switch (tier) {
      case SubscriptionTier.buyerFree:
        return 'Buyer';
      case SubscriptionTier.sellerPremium:
        return 'Seller Premium';
      case SubscriptionTier.proAgent:
        return 'Pro Agent';
    }
  }

  // MOCK: used by AuthNotifier and ProfileScreen until real API wiring lands.
  factory User.mockSelf() {
    return const User(
      id: 'usr_demo_001',
      fullName: 'Aarav Sharma',
      email: 'aarav.sharma@example.com',
      phone: '+91 98765 43210',
      tier: SubscriptionTier.buyerFree,
      city: 'Pune, Maharashtra',
      kycVerified: false,
    );
  }
}
