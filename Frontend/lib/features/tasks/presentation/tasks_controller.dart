import 'package:flutter_riverpod/flutter_riverpod.dart';

final tasksProvider = NotifierProvider<TasksController, List<TaskItem>>(
  TasksController.new,
);

enum TaskFilter {
  all,
  scheduled,
  anytime,
  completed;

  static TaskFilter fromQuery(String? value) => switch (value) {
    'scheduled' => TaskFilter.scheduled,
    'anytime' => TaskFilter.anytime,
    'completed' => TaskFilter.completed,
    _ => TaskFilter.all,
  };
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    this.scheduledAt,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final DateTime? scheduledAt;
  final bool isCompleted;

  TaskItem copyWith({required String title, required DateTime? scheduledAt}) =>
      TaskItem(
        id: id,
        title: title,
        scheduledAt: scheduledAt,
        isCompleted: isCompleted,
      );

  TaskItem withCompletion(bool value) => TaskItem(
    id: id,
    title: title,
    scheduledAt: scheduledAt,
    isCompleted: value,
  );
}

class TasksController extends Notifier<List<TaskItem>> {
  var _nextId = 0;

  @override
  List<TaskItem> build() => const [];

  void add({required String title, DateTime? scheduledAt}) {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) return;

    state = [
      ...state,
      TaskItem(
        id: '${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        title: normalizedTitle,
        scheduledAt: scheduledAt,
      ),
    ];
  }

  void update(
    String id, {
    required String title,
    required DateTime? scheduledAt,
  }) {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) return;

    state = [
      for (final task in state)
        if (task.id == id)
          task.copyWith(title: normalizedTitle, scheduledAt: scheduledAt)
        else
          task,
    ];
  }

  void setCompleted(String id, bool value) {
    state = [
      for (final task in state)
        if (task.id == id) task.withCompletion(value) else task,
    ];
  }

  void remove(String id) {
    state = [
      for (final task in state)
        if (task.id != id) task,
    ];
  }
}
