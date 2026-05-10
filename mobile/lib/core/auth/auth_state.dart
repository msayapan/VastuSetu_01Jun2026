import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import 'token_repository.dart';

/// Lifecycle of authentication.
///
/// `unknown` is used during initial bootstrap so the router can hold on the
/// splash screen while we read storage.
enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.currentUser,
    this.accessToken,
  });

  const AuthState.unknown() : this(status: AuthStatus.unknown);

  const AuthState.signedOut() : this(status: AuthStatus.unauthenticated);

  final AuthStatus status;
  final User? currentUser;
  final String? accessToken;

  bool get isAuthenticated => status == AuthStatus.authenticated;

  AuthState copyWith({
    AuthStatus? status,
    User? currentUser,
    String? accessToken,
  }) {
    return AuthState(
      status: status ?? this.status,
      currentUser: currentUser ?? this.currentUser,
      accessToken: accessToken ?? this.accessToken,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._tokenRepository) : super(const AuthState.unknown()) {
    _bootstrap();
  }

  final TokenRepository _tokenRepository;

  Future<void> _bootstrap() async {
    final String? token = await _tokenRepository.getAccessToken();
    if (token != null && token.isNotEmpty) {
      // Real implementation would call /auth/validate-token and hydrate user.
      state = AuthState(
        status: AuthStatus.authenticated,
        accessToken: token,
        // MOCK: stub until /auth/validate-token wiring lands.
        currentUser: User.mockSelf(),
      );
    } else {
      state = const AuthState.signedOut();
    }
  }

  /// Begin password login. Returns whether OTP is required next.
  /// Real implementation calls VSAuthenticationGateway and inspects risk.
  Future<bool> requestLogin({
    required String identifier,
    required String password,
  }) async {
    // MOCK: pretend the backend always returns "OTP required".
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return true;
  }

  /// Verify the OTP. On success, mint tokens and authenticate.
  Future<void> verifyOtp({required String otp}) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    // MOCK: any 6-digit code succeeds.
    if (otp.length != 6) {
      throw const FormatException('OTP must be 6 digits');
    }
    const String fakeAccess = 'mock.access.token';
    const String fakeRefresh = 'mock.refresh.token';
    await _tokenRepository.saveTokens(
      accessToken: fakeAccess,
      refreshToken: fakeRefresh,
    );
    state = AuthState(
      status: AuthStatus.authenticated,
      accessToken: fakeAccess,
      currentUser: User.mockSelf(),
    );
  }

  Future<void> signOut() async {
    await _tokenRepository.clear();
    state = const AuthState.signedOut();
  }
}

final StateNotifierProvider<AuthNotifier, AuthState> authStateProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((Ref ref) {
  return AuthNotifier(ref.watch(tokenRepositoryProvider));
});
