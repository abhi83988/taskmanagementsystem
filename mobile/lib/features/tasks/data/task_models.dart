enum TaskStatus { pending, completed }

TaskStatus statusFromApi(String value) {
  if (value == "COMPLETED") {
    return TaskStatus.completed;
  }
  return TaskStatus.pending;
}

String statusToApi(TaskStatus value) {
  if (value == TaskStatus.completed) {
    return "COMPLETED";
  }
  return "PENDING";
}

class TaskItem {
  final String id;
  final String title;
  final String? description;
  final TaskStatus status;
  final DateTime createdAt;

  const TaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json["id"] as String,
      title: json["title"] as String,
      description: json["description"] as String?,
      status: statusFromApi(json["status"] as String),
      createdAt: DateTime.parse(json["createdAt"] as String),
    );
  }
}

class TaskPage {
  final List<TaskItem> items;
  final int page;
  final int totalPages;

  const TaskPage({required this.items, required this.page, required this.totalPages});

  factory TaskPage.fromJson(Map<String, dynamic> json) {
    final list = json["items"] as List<dynamic>;
    final meta = json["meta"] as Map<String, dynamic>;
    return TaskPage(
      items: list.map((e) => TaskItem.fromJson(e as Map<String, dynamic>)).toList(),
      page: meta["page"] as int,
      totalPages: meta["totalPages"] as int,
    );
  }
}
