import "dart:async";
import "package:dio/dio.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_secure_storage/flutter_secure_storage.dart";
import "app_config.dart";
import "auth_tokens.dart";
import "token_storage.dart";

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(ref.read(secureStorageProvider));
});

final accessTokenProvider = StateProvider<String?>((ref) => null);

final apiClientProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.read(tokenStorageProvider);
  final dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
  final refreshDio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
  Completer<String?>? refreshCompleter;

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = ref.read(accessTokenProvider);
        if (token != null && token.isNotEmpty) {
          options.headers["Authorization"] = "Bearer $token";
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final request = error.requestOptions;
        if (error.response?.statusCode != 401 || request.extra["retried"] == true) {
          handler.next(error);
          return;
        }

        request.extra["retried"] = true;

        if (refreshCompleter == null) {
          refreshCompleter = Completer<String?>();
          try {
            final refreshToken = await tokenStorage.readRefreshToken();
            if (refreshToken == null || refreshToken.isEmpty) {
              await tokenStorage.clear();
              ref.read(accessTokenProvider.notifier).state = null;
              refreshCompleter!.complete(null);
            } else {
              final response = await refreshDio.post<Map<String, dynamic>>(
                "/auth/refresh",
                data: {"refreshToken": refreshToken},
              );
              final data = response.data!;
              final newAccess = data["accessToken"] as String;
              final newRefresh = data["refreshToken"] as String;
              await tokenStorage.save(
                AuthTokens(accessToken: newAccess, refreshToken: newRefresh),
              );
              ref.read(accessTokenProvider.notifier).state = newAccess;
              refreshCompleter!.complete(newAccess);
            }
          } catch (_) {
            await tokenStorage.clear();
            ref.read(accessTokenProvider.notifier).state = null;
            refreshCompleter!.complete(null);
          }
        }

        final token = await refreshCompleter!.future;
        if (token == null) {
          refreshCompleter = null;
          handler.next(error);
          return;
        }

        refreshCompleter = null;
        request.headers["Authorization"] = "Bearer $token";
        final retry = await dio.fetch(request);
        handler.resolve(retry);
      },
    ),
  );

  return dio;
});
