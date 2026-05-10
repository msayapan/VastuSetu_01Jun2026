import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wrapper around FlutterSecureStorage so the rest of the app talks to a
/// VastuSetu-specific API rather than raw key/value storage.
class SecureStorage {
  SecureStorage(this._storage);

  static const String _kAccessToken = 'vs.accessToken';
  static const String _kRefreshToken = 'vs.refreshToken';
  static const String _kUserJson = 'vs.user';
  static const String _kDeviceId = 'vs.deviceId';

  final FlutterSecureStorage _storage;

  Future<String?> readAccessToken() => _storage.read(key: _kAccessToken);
  Future<void> writeAccessToken(String value) =>
      _storage.write(key: _kAccessToken, value: value);

  Future<String?> readRefreshToken() => _storage.read(key: _kRefreshToken);
  Future<void> writeRefreshToken(String value) =>
      _storage.write(key: _kRefreshToken, value: value);

  Future<String?> readUserJson() => _storage.read(key: _kUserJson);
  Future<void> writeUserJson(String value) =>
      _storage.write(key: _kUserJson, value: value);

  Future<String?> readDeviceId() => _storage.read(key: _kDeviceId);
  Future<void> writeDeviceId(String value) =>
      _storage.write(key: _kDeviceId, value: value);

  Future<void> clearAuth() async {
    await Future.wait<void>(<Future<void>>[
      _storage.delete(key: _kAccessToken),
      _storage.delete(key: _kRefreshToken),
      _storage.delete(key: _kUserJson),
    ]);
  }
}

final Provider<SecureStorage> secureStorageProvider =
    Provider<SecureStorage>((Ref ref) {
  const FlutterSecureStorage backend = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  return SecureStorage(backend);
});
