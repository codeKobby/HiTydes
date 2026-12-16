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
  static const defaultDurationMinutes = 30;

  const TaskItem({
    required this.id,
    required this.title,
    this.scheduledAt,
    this.durationMinutes = defaultDurationMinutes,
    this.isCompleted = false,
    this.completedAt,
  });

  final String id;
  final String title;
  final DateTime? scheduledAt;
  final int durationMinutes;
  final bool isCompleted;
  final DateTime? completedAt;

  TaskItem copyWith({
    required String title,
    required DateTime? scheduledAt,
    int? durationMinutes,
  }) => TaskItem(
    id: id,
    title: title,
    scheduledAt: scheduledAt,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    isCompleted: isCompleted,
    completedAt: completedAt,
  );

  TaskItem withCompletion(bool value, {DateTime? completedAt}) => TaskItem(
    id: id,
    title: title,
    scheduledAt: scheduledAt,
    durationMinutes: durationMinutes,
    isCompleted: value,
    completedAt: value
        ? (isCompleted ? this.completedAt : completedAt ?? DateTime.now())
        : null,
  );
}

class TasksController extends Notifier<List<TaskItem>> {
  var _nextId = 0;

  @override
  List<TaskItem> build() => const [];

  void add({
    required String title,
    DateTime? scheduledAt,
    int durationMinutes = TaskItem.defaultDurationMinutes,
  }) {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) return;

    state = [
      ...state,
      TaskItem(
        id: '${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        title: normalizedTitle,
        scheduledAt: scheduledAt,
        durationMinutes: durationMinutes,
      ),
    ];
  }

  void update(
    String id, {
    required String title,
    required DateTime? scheduledAt,
    int? durationMinutes,
  }) {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) return;

    state = [
      for (final task in state)
        if (task.id == id)
          task.copyWith(
            title: normalizedTitle,
            scheduledAt: scheduledAt,
            durationMinutes: durationMinutes,
          )
        else
          task,
    ];
  }

  void reschedule(
    String id, {
    required DateTime scheduledAt,
    required int durationMinutes,
  }) {
    state = [
      for (final task in state)
        if (task.id == id)
          task.copyWith(
            title: task.title,
            scheduledAt: scheduledAt,
            durationMinutes: durationMinutes,
          )
        else
          task,
    ];
  }

  void setCompleted(String id, bool value, {DateTime? completedAt}) {
    state = [
      for (final task in state)
        if (task.id == id)
          task.withCompletion(value, completedAt: completedAt)
        else
          task,
    ];
  }

  void remove(String id) {
    state = [
      for (final task in state)
        if (task.id != id) task,
    ];
  }
}
