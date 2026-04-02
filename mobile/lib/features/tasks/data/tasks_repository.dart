import "package:dio/dio.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:task_management_mobile/core/api_client.dart";
import "task_models.dart";

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  return TasksRepository(ref.read(apiClientProvider));
});

class TasksRepository {
  final Dio _dio;

  TasksRepository(this._dio);

  Future<TaskPage> list({required int page, required int limit, String? search, String? status}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      "/tasks",
      queryParameters: {
        "page": page,
        "limit": limit,
        if (search != null && search.isNotEmpty) "search": search,
        if (status != null && status.isNotEmpty && status != "ALL") "status": status,
      },
    );
    return TaskPage.fromJson(response.data!);
  }

  Future<void> create({required String title, String? description}) async {
    await _dio.post("/tasks", data: {
      "title": title,
      "description": description,
    });
  }

  Future<void> update({required String id, required String title, String? description}) async {
    await _dio.patch("/tasks/$id", data: {
      "title": title,
      "description": description,
    });
  }

  Future<void> delete(String id) async {
    await _dio.delete("/tasks/$id");
  }

  Future<void> toggle(String id) async {
    await _dio.patch("/tasks/$id/toggle");
  }
}
