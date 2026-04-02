import "package:flutter_secure_storage/flutter_secure_storage.dart";
import "auth_tokens.dart";

class TokenStorage {
  static const _accessKey = "access_token";
  static const _refreshKey = "refresh_token";
  final FlutterSecureStorage _storage;

  const TokenStorage(this._storage);

  Future<void> save(AuthTokens tokens) async {
    await _storage.write(key: _accessKey, value: tokens.accessToken);
    await _storage.write(key: _refreshKey, value: tokens.refreshToken);
  }

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
