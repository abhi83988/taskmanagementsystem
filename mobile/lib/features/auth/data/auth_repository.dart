import "package:dio/dio.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:task_management_mobile/core/api_client.dart";
import "package:task_management_mobile/core/auth_tokens.dart";
import "package:task_management_mobile/core/token_storage.dart";
import "auth_models.dart";

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.read(apiClientProvider),
    ref.read(tokenStorageProvider),
    ref,
  );
});

class AuthRepository {
  final Dio _dio;
  final TokenStorage _tokenStorage;
  final Ref _ref;

  AuthRepository(this._dio, this._tokenStorage, this._ref);

  Future<void> register({required String name, required String email, required String password}) async {
    await _dio.post("/auth/register", data: {
      "name": name,
      "email": email,
      "password": password,
    });
  }

  Future<UserProfile> login({required String email, required String password}) async {
    final response = await _dio.post<Map<String, dynamic>>("/auth/login", data: {
      "email": email,
      "password": password,
    });
    final auth = AuthResponse.fromJson(response.data!);
    await _tokenStorage.save(
      AuthTokens(accessToken: auth.accessToken, refreshToken: auth.refreshToken),
    );
    _ref.read(accessTokenProvider.notifier).state = auth.accessToken;
    return auth.user;
  }

  Future<UserProfile> refresh() async {
    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw DioException(requestOptions: RequestOptions(path: "/auth/refresh"));
    }
    final response = await _dio.post<Map<String, dynamic>>(
      "/auth/refresh",
      data: {"refreshToken": refreshToken},
    );
    final auth = AuthResponse.fromJson(response.data!);
    await _tokenStorage.save(
      AuthTokens(accessToken: auth.accessToken, refreshToken: auth.refreshToken),
    );
    _ref.read(accessTokenProvider.notifier).state = auth.accessToken;
    return auth.user;
  }

  Future<void> logout() async {
    final refreshToken = await _tokenStorage.readRefreshToken();
    try {
      await _dio.post("/auth/logout", data: {"refreshToken": refreshToken});
    } finally {
      await _tokenStorage.clear();
      _ref.read(accessTokenProvider.notifier).state = null;
    }
  }
}
