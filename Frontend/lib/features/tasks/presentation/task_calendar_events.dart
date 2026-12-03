import 'package:flutter_riverpod/flutter_riverpod.dart';

final calendarEventsProvider =
    NotifierProvider<CalendarEventsController, List<CalendarEvent>>(
      CalendarEventsController.new,
    );

class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.startAt,
    required this.endAt,
    this.notes = '',
    this.isAllDay = false,
  });

  final String id;
  final String title;
  final DateTime startAt;
  final DateTime endAt;
  final String notes;
  final bool isAllDay;

  CalendarEvent copyWith({
    required String title,
    required DateTime startAt,
    required DateTime endAt,
    required String notes,
    required bool isAllDay,
  }) => CalendarEvent(
    id: id,
    title: title,
    startAt: startAt,
    endAt: endAt,
    notes: notes,
    isAllDay: isAllDay,
  );
}

class CalendarEventsController extends Notifier<List<CalendarEvent>> {
  var _nextId = 0;

  @override
  List<CalendarEvent> build() => const [];

  void add({
    required String title,
    required DateTime startAt,
    required DateTime endAt,
    required String notes,
    required bool isAllDay,
  }) {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty || !endAt.isAfter(startAt)) return;

    state = [
      ...state,
      CalendarEvent(
        id: '${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        title: normalizedTitle,
        startAt: startAt,
        endAt: endAt,
        notes: notes.trim(),
        isAllDay: isAllDay,
      ),
    ];
  }

  void update(CalendarEvent updatedEvent) {
    final normalizedTitle = updatedEvent.title.trim();
    if (normalizedTitle.isEmpty ||
        !updatedEvent.endAt.isAfter(updatedEvent.startAt)) {
      return;
    }

    state = [
      for (final event in state)
        if (event.id == updatedEvent.id)
          updatedEvent.copyWith(
            title: normalizedTitle,
            startAt: updatedEvent.startAt,
            endAt: updatedEvent.endAt,
            notes: updatedEvent.notes.trim(),
            isAllDay: updatedEvent.isAllDay,
          )
        else
          event,
    ];
  }

  void remove(String id) {
    state = [
      for (final event in state)
        if (event.id != id) event,
    ];
  }
}
