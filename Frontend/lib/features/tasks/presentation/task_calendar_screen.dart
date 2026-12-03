import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material_ui;
import 'package:syncfusion_flutter_calendar/calendar.dart';

import '../../../core/theme/app_tokens.dart';
import 'task_calendar_events.dart';
import 'task_calendar_item_editor.dart';
import 'tasks_controller.dart';

class TaskCalendarScreen extends ConsumerStatefulWidget {
  const TaskCalendarScreen({this.date, super.key});

  final String? date;

  @override
  ConsumerState<TaskCalendarScreen> createState() => _TaskCalendarScreenState();
}

class _TaskCalendarScreenState extends ConsumerState<TaskCalendarScreen> {
  late final CalendarController _calendarController;

  @override
  void initState() {
    super.initState();
    final initialDate = _parseDate(widget.date) ?? DateTime.now();
    _calendarController = CalendarController()
      ..view = CalendarView.month
      ..displayDate = initialDate
      ..selectedDate = initialDate;
  }

  @override
  void didUpdateWidget(covariant TaskCalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) {
      final date = _parseDate(widget.date) ?? DateTime.now();
      _calendarController
        ..displayDate = date
        ..selectedDate = date;
    }
  }

  @override
  void dispose() {
    _calendarController.dispose();
    super.dispose();
  }

  DateTime get _selectedDate =>
      _calendarController.selectedDate ??
      _calendarController.displayDate ??
      DateTime.now();

  Future<void> _createTask({DateTime? initialDate}) async {
    final draft = await showCalendarTaskEditor(
      context,
      initialDate: initialDate ?? _selectedDate,
    );
    if (!mounted || draft == null) return;

    ref
        .read(tasksProvider.notifier)
        .add(
          title: draft.title,
          scheduledAt: draft.scheduledAt,
          durationMinutes: draft.durationMinutes,
        );
  }

  Future<void> _createEvent({DateTime? initialDate}) async {
    final draft = await showCalendarEventEditor(
      context,
      initialDate: initialDate ?? _selectedDate,
    );
    if (!mounted || draft == null) return;

    ref
        .read(calendarEventsProvider.notifier)
        .add(
          title: draft.title,
          startAt: draft.startAt,
          endAt: draft.endAt,
          notes: draft.notes,
          isAllDay: draft.isAllDay,
        );
  }

  Future<void> _editEvent(CalendarEvent event) async {
    final draft = await showCalendarEventEditor(context, event: event);
    if (!mounted || draft == null) return;

    ref
        .read(calendarEventsProvider.notifier)
        .update(
          event.copyWith(
            title: draft.title,
            startAt: draft.startAt,
            endAt: draft.endAt,
            notes: draft.notes,
            isAllDay: draft.isAllDay,
          ),
        );
  }

  void _handleCalendarTap(CalendarTapDetails details) {
    if (details.targetElement == CalendarElement.appointment ||
        details.targetElement == CalendarElement.agenda ||
        details.targetElement == CalendarElement.allDayPanel) {
      final appointment = _firstAppointment(details.appointments);
      if (appointment != null) _showAppointmentActions(appointment);
    }
  }

  void _handleCalendarLongPress(CalendarLongPressDetails details) {
    if (details.targetElement == CalendarElement.appointment ||
        details.targetElement == CalendarElement.agenda ||
        details.targetElement == CalendarElement.allDayPanel) {
      final appointment = _firstAppointment(details.appointments);
      if (appointment != null) _showAppointmentActions(appointment);
      return;
    }
    if (details.date != null) {
      _showCreateOptions(details.date!);
    }
  }

  Future<void> _showCreateOptions(DateTime date) async {
    final action = await showDialog<_CreateChoice>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(
          'Add to ${MaterialLocalizations.of(context).formatMediumDate(date)}',
        ),
        children: [
          SimpleDialogOption(
            key: const Key('calendar-create-task-option'),
            onPressed: () => Navigator.of(context).pop(_CreateChoice.task),
            child: const ListTile(
              leading: Icon(Icons.add_task),
              title: Text('Add task'),
            ),
          ),
          SimpleDialogOption(
            key: const Key('calendar-create-event-option'),
            onPressed: () => Navigator.of(context).pop(_CreateChoice.event),
            child: const ListTile(
              leading: Icon(Icons.event_available_outlined),
              title: Text('Add event'),
            ),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (action) {
      case _CreateChoice.task:
        await _createTask(initialDate: date);
        return;
      case _CreateChoice.event:
        await _createEvent(initialDate: date);
        return;
      case null:
        return;
    }
  }

  Future<void> _showAppointmentActions(Appointment appointment) async {
    final id = appointment.id?.toString() ?? '';
    if (id.startsWith('task:')) {
      await _showTaskActions(id.substring('task:'.length));
    } else if (id.startsWith('event:')) {
      await _showEventActions(id.substring('event:'.length));
    }
  }

  Future<void> _showTaskActions(String id) async {
    final task = _firstWhere(ref.read(tasksProvider), (task) => task.id == id);
    if (task == null || task.scheduledAt == null) return;

    final action = await showDialog<_CalendarAction>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task.title),
        content: Text(
          '${MaterialLocalizations.of(context).formatMediumDate(task.scheduledAt!)} · '
          '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(task.scheduledAt!))}'
          '\n${_durationLabel(task.durationMinutes)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_CalendarAction.close),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () =>
                Navigator.of(context).pop(_CalendarAction.complete),
            icon: const Icon(Icons.check),
            label: const Text('Mark complete'),
          ),
        ],
      ),
    );

    if (!mounted || action != _CalendarAction.complete) return;
    ref.read(tasksProvider.notifier).setCompleted(task.id, true);
  }

  Future<void> _showEventActions(String id) async {
    final event = _firstWhere(
      ref.read(calendarEventsProvider),
      (event) => event.id == id,
    );
    if (event == null) return;

    final action = await showDialog<_CalendarAction>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(event.title),
        content: event.notes.isEmpty ? null : Text(event.notes),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_CalendarAction.close),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(_CalendarAction.delete),
            child: const Text('Delete'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_CalendarAction.edit),
            child: const Text('Edit event'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    switch (action) {
      case _CalendarAction.edit:
        await _editEvent(event);
        return;
      case _CalendarAction.delete:
        ref.read(calendarEventsProvider.notifier).remove(event.id);
        return;
      case _CalendarAction.close:
      case null:
      case _CalendarAction.complete:
        return;
    }
  }

  void _handleAppointmentDragEnd(AppointmentDragEndDetails details) {
    final appointment = details.appointment;
    final droppingTime = details.droppingTime;
    if (appointment is! Appointment || droppingTime == null) return;

    var startAt = droppingTime;
    if (startAt.hour == 0 &&
        startAt.minute == 0 &&
        !appointment.isAllDay &&
        (appointment.startTime.hour != 0 ||
            appointment.startTime.minute != 0)) {
      startAt = DateTime(
        startAt.year,
        startAt.month,
        startAt.day,
        appointment.startTime.hour,
        appointment.startTime.minute,
      );
    }

    final duration = appointment.endTime.difference(appointment.startTime);
    _saveAppointmentTime(appointment, startAt, startAt.add(duration));
  }

  void _handleAppointmentResizeEnd(AppointmentResizeEndDetails details) {
    final appointment = details.appointment;
    final startAt = details.startTime;
    final endAt = details.endTime;
    if (appointment is! Appointment ||
        startAt == null ||
        endAt == null ||
        !endAt.isAfter(startAt)) {
      return;
    }
    _saveAppointmentTime(appointment, startAt, endAt);
  }

  void _saveAppointmentTime(
    Appointment appointment,
    DateTime startAt,
    DateTime endAt,
  ) {
    final id = appointment.id?.toString() ?? '';
    if (id.startsWith('task:')) {
      ref
          .read(tasksProvider.notifier)
          .reschedule(
            id.substring('task:'.length),
            scheduledAt: startAt,
            durationMinutes: endAt.difference(startAt).inMinutes,
          );
      return;
    }
    if (!id.startsWith('event:')) return;

    final eventId = id.substring('event:'.length);
    final event = _firstWhere(
      ref.read(calendarEventsProvider),
      (event) => event.id == eventId,
    );
    if (event == null) return;
    ref
        .read(calendarEventsProvider.notifier)
        .update(
          event.copyWith(
            title: event.title,
            startAt: startAt,
            endAt: endAt,
            notes: event.notes,
            isAllDay: appointment.isAllDay,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    final events = ref.watch(calendarEventsProvider);
    final firstDayOfWeek = MaterialLocalizations.of(
      context,
    ).firstDayOfWeekIndex;
    final appointments = _buildAppointments(tasks, events);
    final locale = Localizations.localeOf(context);
    final colorScheme =
        material_ui.ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          surface: AppColors.surface,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          onSurface: AppColors.textPrimary,
          error: AppColors.error,
        );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to tasks',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Calendar', key: Key('task-calendar-title')),
        actions: [
          IconButton(
            key: const Key('calendar-add-task'),
            tooltip: 'Add task',
            onPressed: _createTask,
            icon: const Icon(Icons.add_task),
          ),
          IconButton(
            key: const Key('calendar-add-event'),
            tooltip: 'Add event',
            onPressed: () => _createEvent(),
            icon: const Icon(Icons.event_available_outlined),
          ),
        ],
      ),
      body: material_ui.Localizations(
        locale: locale,
        delegates: material_ui.GlobalMaterialLocalizations.delegates,
        child: material_ui.Theme(
          data: material_ui.ThemeData(
            useMaterial3: true,
            colorScheme: colorScheme,
          ),
          child: material_ui.Material(
            color: AppColors.surface,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    0,
                  ),
                  child: Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xs,
                    children: [
                      _CalendarLegendItem(
                        color: AppColors.primary,
                        label: 'Tasks',
                      ),
                      _CalendarLegendItem(
                        color: AppColors.secondary,
                        label: 'Events',
                      ),
                      Text(
                        'Tap an item to manage it · drag to reschedule',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SfCalendar(
                    key: const Key('task-syncfusion-calendar'),
                    controller: _calendarController,
                    view: CalendarView.month,
                    allowedViews: const [
                      CalendarView.day,
                      CalendarView.week,
                      CalendarView.workWeek,
                      CalendarView.month,
                      CalendarView.schedule,
                      CalendarView.timelineDay,
                      CalendarView.timelineWeek,
                      CalendarView.timelineWorkWeek,
                      CalendarView.timelineMonth,
                    ],
                    dataSource: _TaskCalendarDataSource(appointments),
                    firstDayOfWeek: firstDayOfWeek == 0 ? 7 : firstDayOfWeek,
                    showDatePickerButton: true,
                    showNavigationArrow: true,
                    allowDragAndDrop: true,
                    allowAppointmentResize: true,
                    appointmentTimeTextFormat: 'hh:mm a',
                    appointmentTextStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    todayHighlightColor: AppColors.primary,
                    monthViewSettings: MonthViewSettings(
                      dayFormat: 'EEE',
                      numberOfWeeksInView: 6,
                      appointmentDisplayCount: 3,
                      appointmentDisplayMode:
                          MonthAppointmentDisplayMode.appointment,
                      showAgenda: true,
                      showTrailingAndLeadingDates: true,
                      monthCellStyle: MonthCellStyle(
                        backgroundColor: AppColors.surface,
                        todayBackgroundColor: AppColors.surface,
                        textStyle: const TextStyle(
                          color: AppColors.textPrimary,
                        ),
                        leadingDatesTextStyle: const TextStyle(
                          color: AppColors.disabled,
                        ),
                        trailingDatesTextStyle: const TextStyle(
                          color: AppColors.disabled,
                        ),
                      ),
                    ),
                    onTap: _handleCalendarTap,
                    onLongPress: _handleCalendarLongPress,
                    onDragEnd: _handleAppointmentDragEnd,
                    onAppointmentResizeEnd: _handleAppointmentResizeEnd,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarLegendItem extends StatelessWidget {
  const _CalendarLegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: AppSpacing.xs),
      Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

class _TaskCalendarDataSource extends CalendarDataSource<Appointment> {
  _TaskCalendarDataSource(List<Appointment> appointments) {
    this.appointments = appointments;
  }
}

List<Appointment> _buildAppointments(
  List<TaskItem> tasks,
  List<CalendarEvent> events,
) {
  final appointments = <Appointment>[];
  for (final task in tasks) {
    final startAt = task.scheduledAt;
    if (task.isCompleted || startAt == null) continue;

    appointments.add(
      Appointment(
        id: 'task:${task.id}',
        startTime: startAt,
        endTime: startAt.add(Duration(minutes: task.durationMinutes)),
        subject: task.title,
        color: AppColors.primary,
        notes: 'Task',
      ),
    );
  }

  appointments.addAll(
    events.map(
      (event) => Appointment(
        id: 'event:${event.id}',
        startTime: event.startAt,
        endTime: event.endAt,
        subject: event.title,
        color: AppColors.secondary,
        notes: event.notes,
        isAllDay: event.isAllDay,
      ),
    ),
  );
  return appointments;
}

Appointment? _firstAppointment(List? appointments) {
  if (appointments == null) return null;
  for (final appointment in appointments) {
    if (appointment is Appointment) return appointment;
  }
  return null;
}

T? _firstWhere<T>(Iterable<T> values, bool Function(T) matches) {
  for (final value in values) {
    if (matches(value)) return value;
  }
  return null;
}

enum _CalendarAction { close, edit, delete, complete }

enum _CreateChoice { task, event }

String _durationLabel(int minutes) => switch (minutes) {
  60 => '1 hour',
  90 => '1 hour 30 minutes',
  120 => '2 hours',
  _ => '$minutes minutes',
};

DateTime? _parseDate(String? value) {
  final parsed = value == null ? null : DateTime.tryParse(value);
  return parsed == null
      ? null
      : DateTime(parsed.year, parsed.month, parsed.day);
}
