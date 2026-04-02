import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:task_management_mobile/features/auth/state/auth_state.dart";
import "package:task_management_mobile/features/tasks/data/task_models.dart";
import "package:task_management_mobile/features/tasks/state/tasks_state.dart";
import "package:task_management_mobile/shared/error_text.dart";

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      try {
        await ref.read(tasksControllerProvider.notifier).refreshList();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(friendlyError(e))),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _addOrEditDialog({TaskItem? task}) async {
    final titleCtrl = TextEditingController(text: task?.title ?? "");
    final descriptionCtrl = TextEditingController(text: task?.description ?? "");

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(task == null ? "Add Task" : "Edit Task"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: "Title")),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionCtrl,
                decoration: const InputDecoration(labelText: "Description"),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text("Save")),
          ],
        );
      },
    );

    if (saved != true) return;

    try {
      if (task == null) {
        await ref.read(tasksControllerProvider.notifier).create(
              title: titleCtrl.text.trim(),
              description: descriptionCtrl.text.trim(),
            );
      } else {
        await ref.read(tasksControllerProvider.notifier).update(
              id: task.id,
              title: titleCtrl.text.trim(),
              description: descriptionCtrl.text.trim(),
            );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(task == null ? "Task added" : "Task updated")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyError(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tasksControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Task Dashboard"),
        actions: [
          IconButton(
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditDialog(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: "Search by title",
                    suffixIcon: IconButton(
                      onPressed: () async {
                        ref.read(tasksControllerProvider.notifier).setSearch(_searchCtrl.text.trim());
                        try {
                          await ref.read(tasksControllerProvider.notifier).refreshList();
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(friendlyError(e))),
                          );
                        }
                      },
                      icon: const Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: state.status,
                  items: const [
                    DropdownMenuItem(value: "ALL", child: Text("All")),
                    DropdownMenuItem(value: "PENDING", child: Text("Pending")),
                    DropdownMenuItem(value: "COMPLETED", child: Text("Completed")),
                  ],
                  onChanged: (value) async {
                    if (value == null) return;
                    ref.read(tasksControllerProvider.notifier).setStatus(value);
                    try {
                      await ref.read(tasksControllerProvider.notifier).refreshList();
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(friendlyError(e))),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(tasksControllerProvider.notifier).refreshList(),
              child: state.loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: state.items.length,
                      itemBuilder: (context, index) {
                        final task = state.items[index];
                        final completed = task.status == TaskStatus.completed;
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                            title: Text(task.title),
                            subtitle: Text(task.description == null || task.description!.isEmpty
                                ? "No description"
                                : task.description!),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                try {
                                  if (value == "toggle") {
                                    await ref.read(tasksControllerProvider.notifier).toggle(task.id);
                                  } else if (value == "edit") {
                                    await _addOrEditDialog(task: task);
                                  } else if (value == "delete") {
                                    await ref.read(tasksControllerProvider.notifier).delete(task.id);
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Task deleted")),
                                    );
                                  }
                                } catch (e) {
                                  if (!mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(friendlyError(e))),
                                  );
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: "toggle",
                                  child: Text(completed ? "Mark Pending" : "Mark Completed"),
                                ),
                                const PopupMenuItem(value: "edit", child: Text("Edit")),
                                const PopupMenuItem(value: "delete", child: Text("Delete")),
                              ],
                            ),
                            leading: CircleAvatar(
                              backgroundColor:
                                  completed ? Colors.green.withValues(alpha: 0.15) : Colors.orange.withValues(alpha: 0.2),
                              child: Icon(
                                completed ? Icons.check : Icons.pending,
                                color: completed ? Colors.green : Colors.orange,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: state.page > 1
                        ? () async {
                            try {
                              await ref.read(tasksControllerProvider.notifier).load(page: state.page - 1);
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(friendlyError(e))),
                              );
                            }
                          }
                        : null,
                    child: const Text("Previous"),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text("${state.page}/${state.totalPages}"),
                ),
                Expanded(
                  child: OutlinedButton(
                    onPressed: state.page < state.totalPages
                        ? () async {
                            try {
                              await ref.read(tasksControllerProvider.notifier).load(page: state.page + 1);
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(friendlyError(e))),
                              );
                            }
                          }
                        : null,
                    child: const Text("Next"),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
