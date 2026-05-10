import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/secure_storage.dart';

/// Read/write of auth tokens. Kept thin so AuthNotifier can swap in a
/// fake repository in tests without touching FlutterSecureStorage.
class TokenRepository {
  TokenRepository(this._storage);

  final SecureStorage _storage;

  Future<String?> getAccessToken() => _storage.readAccessToken();
  Future<String?> getRefreshToken() => _storage.readRefreshToken();

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.writeAccessToken(accessToken);
    await _storage.writeRefreshToken(refreshToken);
  }

  Future<void> clear() => _storage.clearAuth();
}

final Provider<TokenRepository> tokenRepositoryProvider =
    Provider<TokenRepository>((Ref ref) {
  return TokenRepository(ref.watch(secureStorageProvider));
});
