import "package:dio/dio.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:task_management_mobile/features/auth/data/auth_models.dart";
import "package:task_management_mobile/features/auth/data/auth_repository.dart";

final authControllerProvider = AsyncNotifierProvider<AuthController, UserProfile?>(AuthController.new);

class AuthController extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    final repository = ref.read(authRepositoryProvider);
    try {
      return await repository.refresh();
    } on DioException {
      return null;
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(authRepositoryProvider);
      return repository.login(email: email, password: password);
    });
  }

  Future<void> register({required String name, required String email, required String password}) async {
    final repository = ref.read(authRepositoryProvider);
    await repository.register(name: name, email: email, password: password);
  }

  Future<void> logout() async {
    final repository = ref.read(authRepositoryProvider);
    await repository.logout();
    state = const AsyncData(null);
  }
}
