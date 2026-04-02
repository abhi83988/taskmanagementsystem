import "package:dio/dio.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:task_management_mobile/features/tasks/data/task_models.dart";
import "package:task_management_mobile/features/tasks/data/tasks_repository.dart";

class TasksState {
  final bool loading;
  final List<TaskItem> items;
  final int page;
  final int totalPages;
  final String search;
  final String status;

  const TasksState({
    required this.loading,
    required this.items,
    required this.page,
    required this.totalPages,
    required this.search,
    required this.status,
  });

  const TasksState.initial()
      : loading = false,
        items = const [],
        page = 1,
        totalPages = 1,
        search = "",
        status = "ALL";

  TasksState copyWith({
    bool? loading,
    List<TaskItem>? items,
    int? page,
    int? totalPages,
    String? search,
    String? status,
  }) {
    return TasksState(
      loading: loading ?? this.loading,
      items: items ?? this.items,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      search: search ?? this.search,
      status: status ?? this.status,
    );
  }
}

final tasksControllerProvider = NotifierProvider<TasksController, TasksState>(TasksController.new);

class TasksController extends Notifier<TasksState> {
  @override
  TasksState build() {
    return const TasksState.initial();
  }

  Future<void> load({int? page}) async {
    final repository = ref.read(tasksRepositoryProvider);
    final nextPage = page ?? state.page;
    state = state.copyWith(loading: true);
    try {
      final data = await repository.list(
        page: nextPage,
        limit: 10,
        search: state.search,
        status: state.status,
      );
      state = state.copyWith(
        loading: false,
        items: data.items,
        page: data.page,
        totalPages: data.totalPages,
      );
    } on DioException {
      state = state.copyWith(loading: false);
      rethrow;
    }
  }

  Future<void> refreshList() async {
    await load(page: 1);
  }

  void setSearch(String value) {
    state = state.copyWith(search: value);
  }

  void setStatus(String value) {
    state = state.copyWith(status: value);
  }

  Future<void> create({required String title, String? description}) async {
    final repository = ref.read(tasksRepositoryProvider);
    await repository.create(title: title, description: description);
    await refreshList();
  }

  Future<void> update({required String id, required String title, String? description}) async {
    final repository = ref.read(tasksRepositoryProvider);
    await repository.update(id: id, title: title, description: description);
    await load();
  }

  Future<void> delete(String id) async {
    final repository = ref.read(tasksRepositoryProvider);
    await repository.delete(id);
    await load();
  }

  Future<void> toggle(String id) async {
    final repository = ref.read(tasksRepositoryProvider);
    await repository.toggle(id);
    await load();
  }
}
