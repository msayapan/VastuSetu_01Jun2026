/// Backend API endpoint paths.
///
/// Base URL is configured via `--dart-define=API_BASE_URL=...` at build time.
/// Defaults to local dev. Update in CI for staging/prod.
class ApiEndpoints {
  const ApiEndpoints._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api-dev.vastusetu.com',
  );

  // Auth (VSAuthenticationGateway)
  static const String login = '/auth/login';
  static const String validateToken = '/auth/validate-token';
  static const String refreshToken = '/auth/refresh-token';
  static const String logout = '/auth/logout';
  static const String challenge = '/auth/challenge';
  static const String riskScore = '/auth/risk-score';

  // User (VSUserGateway)
  static const String register = '/users/register';
  static String userById(String id) => '/users/$id';
  static String kyc(String id) => '/users/$id/kyc';
  static String subscriptions(String id) => '/users/$id/subscriptions';
  static String devices(String id) => '/users/$id/devices';
  static String preferences(String id) => '/users/$id/preferences';

  // Property (VSPropertyGateway)
  static const String propertySearch = '/properties/search';
  static String propertyById(String id) => '/properties/$id';

  // Navigation (VSNavigationGateway)
  static const String nearbyAmenities = '/navigation/amenities';
  static const String commuteTime = '/navigation/commute';

  // Payment (VSPaymentGateway)
  static const String createOrder = '/payments/orders';
  static const String verifyPayment = '/payments/verify';

  // Customer service (VSCustomerServiceGateway)
  static const String chat = '/support/chat';
  static const String tickets = '/support/tickets';

  // Reward / 5-star trust (VSRewardGateway)
  static String builderRating(String id) => '/rewards/builders/$id';
}
