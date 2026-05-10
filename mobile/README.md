# VastuSetu — Mobile

Single-codebase mobile app for Android + iOS, built with Flutter.

## Stack

- **Flutter 3.19+** / **Dart 3.x**
- **Riverpod 2.5+** for state
- **go_router 14+** for navigation with auth-aware redirects
- **dio 5+** for HTTP with auth interceptor
- **flutter_secure_storage 9+** for token storage (Keychain on iOS, Keystore on Android)
- **freezed** + **json_serializable** for immutable models
- **intl** for ₹ currency + locale-aware dates
- **google_fonts** for Inter typography

## Prerequisites

- Flutter 3.19+ (`flutter doctor` should be clean)
- Xcode 15+ (for iOS builds; macOS only)
- Android Studio with Android SDK 34+ (for Android builds)
- A simulator or physical device

## Quick start

```bash
flutter pub get
flutter run
```

By default the app talks to `http://10.0.2.2:8101` (Android emulator → host) / `http://localhost:8101` (iOS simulator). Override with:

```bash
flutter run --dart-define=API_BASE_URL=https://api-dev.vastusetu.com
```

The base URL list lives at `lib/core/api/api_endpoints.dart`.

## Project layout

```
lib/
├── main.dart                            # Bootstrap + ProviderScope
├── app/
│   ├── app.dart                         # Root MaterialApp.router
│   ├── router.dart                      # go_router config + auth redirects
│   └── theme.dart                       # VastuSetu palette + typography
├── core/
│   ├── api/                             # dio client, interceptors, endpoint constants
│   ├── auth/                            # AuthState provider + token repository
│   ├── models/                          # User, Property, ApiResponse<T>, mock_data
│   └── storage/                         # secure_storage wrapper
├── features/
│   ├── auth/screens/                    # splash, welcome, login, otp, kyc_upload, permissions
│   ├── home/screens/                    # home_screen (with bottom nav)  ← fully implemented
│   ├── search/screens/                  # search, property_list  (stubs)
│   ├── property/screens/                # property_detail              ← fully implemented
│   ├── profile/screens/                 # profile, saved, alerts, subscription, devices (stubs)
│   ├── seller/screens/                  # sell_property, seller_dashboard, ad_campaign (stubs)
│   ├── support/screens/                 # support (stub)
│   ├── navigation/screens/              # commute (stub)
│   └── builder/screens/                 # builder_profile (stub)
└── shared/
    ├── widgets/                         # VsButton, VsTextField, VsAppBar, PropertyCard, VsStubScreen
    └── extensions/                      # context_extensions
```

## Theme

`lib/app/theme.dart` defines `VsColors`, `VsRadius`, `VsSpacing`, and `buildVsTheme()`. The website mirrors these tokens — keep them in sync.

| Token | Value |
|---|---|
| `VsColors.primary` | `#D2691E` (warm orange-brown) |
| `VsColors.accent` | `#FFD700` (gold) |
| `VsColors.charcoal` | `#363636` |
| `VsColors.background` | `#FAF7F2` |

## Routing

Routes are defined as constants in `lib/app/router.dart::VsRoutes`. The router watches `authStateProvider` and redirects based on `AuthStatus`:

- Public: `/`, `/welcome`, `/login`, `/otp` — accessible without auth.
- Protected: everything else — redirects to `/login` if not authenticated.

## Building

```bash
# Debug
flutter build apk --debug
flutter build ios --debug --no-codesign

# Release (requires signing config)
flutter build apk --release
flutter build appbundle --release   # for Play Store
flutter build ipa --release         # macOS only
```

CI builds and uploads signed APK/AAB/IPA to GitHub Releases via `.github/workflows/release-mobile.yml` (tag pattern `vmobile-X.Y.Z`).

## Icons

App launcher icon is generated from `flutter_launcher_icons.yaml`:

```bash
flutter pub run flutter_launcher_icons
```

This produces all required Android density buckets and iOS sizes from a single source PNG. Source asset: `assets/icons/launcher.png` (provided).

## Permissions

| Permission | Why | Where requested |
|---|---|---|
| Location | Nearby properties, commute calculation, device risk scoring | `permissions_screen.dart` |
| Camera | KYC document upload, property photos | `kyc_upload_screen.dart`, seller listing flow |
| Photo library | Property photo upload | seller listing flow |
| Notifications | Search alerts, payment receipts, ticket updates | `permissions_screen.dart` |
| Biometric | Face ID / Fingerprint login (Phase 5) | login flow |
| Contacts | Optional referral feature (Phase 5) | profile / referral |

Configured in `android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist`.

## What's implemented vs stubbed

| Screen | Status |
|---|---|
| Splash | ✓ Implemented |
| Welcome (intro carousel) | ✓ Implemented |
| Login (email/phone + password) | ✓ Implemented |
| OTP verification | ✓ Implemented |
| Home (feed + bottom nav) | ✓ Implemented |
| Property detail | ✓ Implemented |
| KYC upload | Stub |
| Permissions | Stub |
| Search / Property list | Stub |
| Profile + sub-screens (saved, alerts, subscription, devices) | Stubs |
| Seller (listing form, dashboard, ad campaigns) | Stubs |
| Support, Commute, Builder profile | Stubs |

## Testing

```bash
flutter test
flutter test --coverage
```

Widget tests for the implemented screens are deferred to a later phase.

## Code conventions

- Use `const` constructors wherever possible.
- Theme values come from `VsColors`/`VsRadius`/`VsSpacing` — never hardcode hex / pixels in screens.
- Riverpod providers live next to their feature.
- Screens stay under ~250 LOC. Extract widgets into `shared/widgets/` when reused.
- Run `dart format .` and `flutter analyze` before pushing — both are CI-enforced.
