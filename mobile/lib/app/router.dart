import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/auth_state.dart';
import '../features/auth/screens/kyc_upload_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/otp_screen.dart';
import '../features/auth/screens/permissions_screen.dart';
import '../features/auth/screens/splash_screen.dart';
import '../features/auth/screens/welcome_screen.dart';
import '../features/builder/screens/builder_profile_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/navigation/screens/commute_screen.dart';
import '../features/profile/screens/device_management_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/saved_properties_screen.dart';
import '../features/profile/screens/search_alerts_screen.dart';
import '../features/profile/screens/subscription_screen.dart';
import '../features/property/screens/property_detail_screen.dart';
import '../features/search/screens/property_list_screen.dart';
import '../features/search/screens/search_screen.dart';
import '../features/seller/screens/ad_campaign_screen.dart';
import '../features/seller/screens/sell_property_screen.dart';
import '../features/seller/screens/seller_dashboard_screen.dart';
import '../features/support/screens/support_screen.dart';

/// Route path constants. Use these everywhere instead of string literals.
class VsRoutes {
  const VsRoutes._();

  // Public
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String otp = '/otp';

  // Protected
  static const String home = '/home';
  static const String search = '/search';
  static const String propertyList = '/search/list';
  static const String propertyDetail = '/property/:id';
  static const String profile = '/profile';
  static const String savedProperties = '/profile/saved';
  static const String searchAlerts = '/profile/alerts';
  static const String subscription = '/profile/subscription';
  static const String devices = '/profile/devices';
  static const String kyc = '/kyc';
  static const String permissions = '/permissions';
  static const String sell = '/sell';
  static const String sellerDashboard = '/sell/dashboard';
  static const String adCampaign = '/sell/campaigns';
  static const String support = '/support';
  static const String commute = '/commute';
  static const String builderProfile = '/builder/:id';
}

/// Routes accessible without auth.
const Set<String> _publicRoutes = <String>{
  VsRoutes.splash,
  VsRoutes.welcome,
  VsRoutes.login,
  VsRoutes.otp,
};

bool _isPublicLocation(String location) {
  for (final String path in _publicRoutes) {
    if (location == path) return true;
  }
  return false;
}

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  // Listen so the router rebuilds redirects when auth state changes.
  final AuthState auth = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: VsRoutes.splash,
    debugLogDiagnostics: false,
    redirect: (BuildContext context, GoRouterState state) {
      final String location = state.matchedLocation;
      final bool isPublic = _isPublicLocation(location);

      // While bootstrapping, do not redirect away from splash.
      if (auth.status == AuthStatus.unknown) {
        return location == VsRoutes.splash ? null : VsRoutes.splash;
      }

      final bool authed = auth.status == AuthStatus.authenticated;

      if (!authed && !isPublic) {
        return VsRoutes.login;
      }
      if (authed && isPublic && location != VsRoutes.splash) {
        return VsRoutes.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: VsRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: VsRoutes.welcome,
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: VsRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: VsRoutes.otp,
        builder: (BuildContext _, GoRouterState state) {
          final Object? extra = state.extra;
          final String identifier =
              extra is String ? extra : 'your registered number';
          return OtpScreen(identifier: identifier);
        },
      ),
      GoRoute(
        path: VsRoutes.home,
        builder: (_, __) => const HomeScreen(),
      ),
      GoRoute(
        path: VsRoutes.search,
        builder: (_, __) => const SearchScreen(),
      ),
      GoRoute(
        path: VsRoutes.propertyList,
        builder: (_, __) => const PropertyListScreen(),
      ),
      GoRoute(
        path: VsRoutes.propertyDetail,
        builder: (BuildContext _, GoRouterState state) {
          final String id = state.pathParameters['id'] ?? '';
          return PropertyDetailScreen(propertyId: id);
        },
      ),
      GoRoute(
        path: VsRoutes.profile,
        builder: (_, __) => const ProfileScreen(),
      ),
      GoRoute(
        path: VsRoutes.savedProperties,
        builder: (_, __) => const SavedPropertiesScreen(),
      ),
      GoRoute(
        path: VsRoutes.searchAlerts,
        builder: (_, __) => const SearchAlertsScreen(),
      ),
      GoRoute(
        path: VsRoutes.subscription,
        builder: (_, __) => const SubscriptionScreen(),
      ),
      GoRoute(
        path: VsRoutes.devices,
        builder: (_, __) => const DeviceManagementScreen(),
      ),
      GoRoute(
        path: VsRoutes.kyc,
        builder: (_, __) => const KycUploadScreen(),
      ),
      GoRoute(
        path: VsRoutes.permissions,
        builder: (_, __) => const PermissionsScreen(),
      ),
      GoRoute(
        path: VsRoutes.sell,
        builder: (_, __) => const SellPropertyScreen(),
      ),
      GoRoute(
        path: VsRoutes.sellerDashboard,
        builder: (_, __) => const SellerDashboardScreen(),
      ),
      GoRoute(
        path: VsRoutes.adCampaign,
        builder: (_, __) => const AdCampaignScreen(),
      ),
      GoRoute(
        path: VsRoutes.support,
        builder: (_, __) => const SupportScreen(),
      ),
      GoRoute(
        path: VsRoutes.commute,
        builder: (_, __) => const CommuteScreen(),
      ),
      GoRoute(
        path: VsRoutes.builderProfile,
        builder: (BuildContext _, GoRouterState state) {
          final String id = state.pathParameters['id'] ?? '';
          return BuilderProfileScreen(builderId: id);
        },
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) => Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No screen for ${state.matchedLocation}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
});
