import '../../tasks/presentation/task_calendar_events.dart';
import '../../tasks/presentation/task_date_format.dart';
import '../../tasks/presentation/tasks_controller.dart';

enum HomeUpcomingItemKind { task, event }

class HomeUpcomingItem {
  const HomeUpcomingItem({
    required this.id,
    required this.title,
    required this.startAt,
    required this.kind,
    this.isAllDay = false,
  });

  final String id;
  final String title;
  final DateTime startAt;
  final HomeUpcomingItemKind kind;
  final bool isAllDay;
}

List<HomeUpcomingItem> upcomingHomeItems({
  required Iterable<TaskItem> tasks,
  required Iterable<CalendarEvent> events,
  required DateTime today,
  int limit = 3,
}) {
  final firstDay = taskDateOnly(today).add(const Duration(days: 1));
  final endExclusive = firstDay.add(const Duration(days: 7));
  final upcoming = <HomeUpcomingItem>[];

  for (final task in tasks) {
    final scheduledAt = task.scheduledAt;
    if (task.isCompleted || scheduledAt == null) continue;
    final scheduledDay = taskDateOnly(scheduledAt);
    if (scheduledDay.isBefore(firstDay) ||
        !scheduledDay.isBefore(endExclusive)) {
      continue;
    }
    upcoming.add(
      HomeUpcomingItem(
        id: task.id,
        title: task.title,
        startAt: scheduledAt,
        kind: HomeUpcomingItemKind.task,
      ),
    );
  }

  for (final event in events) {
    final eventDay = taskDateOnly(event.startAt);
    if (eventDay.isBefore(firstDay) || !eventDay.isBefore(endExclusive)) {
      continue;
    }
    upcoming.add(
      HomeUpcomingItem(
        id: event.id,
        title: event.title,
        startAt: event.startAt,
        kind: HomeUpcomingItemKind.event,
        isAllDay: event.isAllDay,
      ),
    );
  }

  upcoming.sort((first, second) {
    final byStart = first.startAt.compareTo(second.startAt);
    if (byStart != 0) return byStart;

    final byKind = first.kind.index.compareTo(second.kind.index);
    if (byKind != 0) return byKind;
    return first.title.compareTo(second.title);
  });

  return upcoming.take(limit).toList(growable: false);
}
