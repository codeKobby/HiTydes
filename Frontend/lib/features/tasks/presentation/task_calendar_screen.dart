import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hitydes/core/icons/app_icon.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_ui/material_ui.dart' as material_ui;
import 'package:syncfusion_flutter_calendar/calendar.dart';

import '../../../core/theme/app_tokens.dart';
import 'task_completion_feedback.dart';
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
  late DateTime _selectedDate;
  late CalendarView _calendarView;
  _CalendarFilter _filter = _CalendarFilter.all;

  static const _calendarViews = [
    CalendarView.month,
    CalendarView.week,
    CalendarView.workWeek,
    CalendarView.day,
    CalendarView.schedule,
    CalendarView.timelineWeek,
    CalendarView.timelineWorkWeek,
    CalendarView.timelineDay,
    CalendarView.timelineMonth,
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = _dateOnly(_parseDate(widget.date) ?? DateTime.now());
    _calendarView = CalendarView.month;
    _calendarController = CalendarController()
      ..view = _calendarView
      ..displayDate = _selectedDate
      ..selectedDate = _selectedDate;
  }

  @override
  void didUpdateWidget(covariant TaskCalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) {
      _setSelectedDate(_parseDate(widget.date) ?? DateTime.now());
    }
  }

  @override
  void dispose() {
    _calendarController.dispose();
    super.dispose();
  }

  void _setSelectedDate(DateTime date, {bool updateCalendar = true}) {
    final selectedDate = _dateOnly(date);
    if (updateCalendar) {
      _calendarController
        ..displayDate = selectedDate
        ..selectedDate = selectedDate;
    }
    if (_isSameDay(_selectedDate, selectedDate)) return;
    setState(() => _selectedDate = selectedDate);
  }

  void _selectCalendarView(CalendarView view) {
    if (_calendarView == view) return;
    setState(() => _calendarView = view);
    _calendarController.view = view;
  }

  void _handleViewChanged(ViewChangedDetails details) {
    if (details.visibleDates.isEmpty) return;
    final view = _calendarController.view ?? _calendarView;
    final selectedDateIsVisible = details.visibleDates.any(
      (date) => _isSameDay(date, _selectedDate),
    );
    final visibleDate = selectedDateIsVisible
        ? _selectedDate
        : _dateOnly(
            _calendarController.displayDate ?? details.visibleDates.first,
          );

    if (_calendarView == view && _isSameDay(_selectedDate, visibleDate)) {
      return;
    }
    if (!selectedDateIsVisible) _calendarController.selectedDate = visibleDate;
    setState(() {
      _calendarView = view;
      _selectedDate = visibleDate;
    });
  }

  void _goToToday() => _setSelectedDate(DateTime.now());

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

  Future<void> _editTask(TaskItem task) async {
    final draft = await showCalendarTaskEditor(
      context,
      initialDate: task.scheduledAt ?? _selectedDate,
      task: task,
    );
    if (!mounted || draft == null) return;

    ref
        .read(tasksProvider.notifier)
        .update(
          task.id,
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
    if (details.date != null) {
      _setSelectedDate(details.date!, updateCalendar: false);
    }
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
      _setSelectedDate(details.date!, updateCalendar: false);
      _showCreateOptions(details.date!);
    }
  }

  Future<void> _showCreateOptions(DateTime date) async {
    final action = await showModalBottomSheet<_CreateChoice>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add to ${MaterialLocalizations.of(context).formatMediumDate(date)}',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xs),
              ListTile(
                key: const Key('calendar-add-task'),
                leading: const AppIcon(
                  AppIcons.addTask,
                  color: AppColors.primary,
                ),
                title: const Text('Add task'),
                onTap: () => Navigator.of(context).pop(_CreateChoice.task),
              ),
              ListTile(
                key: const Key('calendar-add-event'),
                leading: const AppIcon(
                  AppIcons.calendarAvailable,
                  color: AppColors.secondary,
                ),
                title: const Text('Add event'),
                onTap: () => Navigator.of(context).pop(_CreateChoice.event),
              ),
            ],
          ),
        ),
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
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(_CalendarAction.edit),
            icon: const AppIcon(AppIcons.edit),
            label: const Text('Edit'),
          ),
          FilledButton.icon(
            onPressed: () =>
                Navigator.of(context).pop(_CalendarAction.complete),
            icon: const AppIcon(AppIcons.check),
            label: const Text('Mark complete'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    switch (action) {
      case _CalendarAction.edit:
        await _editTask(task);
        return;
      case _CalendarAction.complete:
        setTaskCompletionWithUndo(
          context: context,
          controller: ref.read(tasksProvider.notifier),
          task: task,
          isCompleted: true,
        );
        return;
      case _CalendarAction.close:
      case _CalendarAction.delete:
      case null:
        return;
    }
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

  void _viewAllSelectedDate() => _selectCalendarView(CalendarView.schedule);

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    final events = ref.watch(calendarEventsProvider);
    final allAppointments = _buildAppointments(tasks, events);
    final appointments = allAppointments
        .where((appointment) => _matchesFilter(appointment, _filter))
        .toList();
    final selectedDateAppointments = allAppointments
        .where(
          (appointment) => _appointmentOccursOn(appointment, _selectedDate),
        )
        .toList();
    final selectedTaskCount = selectedDateAppointments
        .where((appointment) => _isTaskAppointment(appointment))
        .length;
    final selectedEventCount =
        selectedDateAppointments.length - selectedTaskCount;
    final firstDayOfWeek = MaterialLocalizations.of(
      context,
    ).firstDayOfWeekIndex;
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to tasks',
          onPressed: () => context.pop(),
          icon: const AppIcon(AppIcons.back),
        ),
        title: const Text('Calendar', key: Key('task-calendar-title')),
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('calendar-add'),
        tooltip: 'Add task or event',
        onPressed: () => _showCreateOptions(_selectedDate),
        child: const AppIcon(AppIcons.add),
      ),
      body: material_ui.Localizations(
        locale: locale,
        delegates: material_ui.GlobalMaterialLocalizations.delegates,
        child: material_ui.Theme(
          data: material_ui.Theme.of(
            context,
          ).copyWith(colorScheme: colorScheme),
          child: material_ui.Material(
            color: AppColors.surface,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.xs,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 3,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _SelectedDateSummary(
                          date: _selectedDate,
                          taskCount: selectedTaskCount,
                          eventCount: selectedEventCount,
                        ),
                      ),
                      IconButton(
                        key: const Key('calendar-today'),
                        tooltip: 'Go to today',
                        onPressed: _goToToday,
                        icon: const AppIcon(AppIcons.today),
                      ),
                      TextButton(
                        key: const Key('calendar-view-all'),
                        onPressed: _viewAllSelectedDate,
                        child: const Text('View all'),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SegmentedButton<_CalendarFilter>(
                          key: const Key('calendar-type-filter'),
                          showSelectedIcon: false,
                          selected: {_filter},
                          segments: const [
                            ButtonSegment(
                              value: _CalendarFilter.all,
                              label: Text('All'),
                            ),
                            ButtonSegment(
                              value: _CalendarFilter.tasks,
                              label: Text('Tasks'),
                            ),
                            ButtonSegment(
                              value: _CalendarFilter.events,
                              label: Text('Events'),
                            ),
                          ],
                          onSelectionChanged: (selection) {
                            if (selection.isNotEmpty) {
                              setState(() => _filter = selection.first);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _CalendarViewMenu(
                        selectedView: _calendarView,
                        onSelected: _selectCalendarView,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SfCalendar(
                    key: const Key('task-syncfusion-calendar'),
                    controller: _calendarController,
                    view: _calendarView,
                    dataSource: _TaskCalendarDataSource(appointments),
                    firstDayOfWeek: firstDayOfWeek == 0 ? 7 : firstDayOfWeek,
                    headerHeight: 48,
                    headerStyle: const CalendarHeaderStyle(
                      backgroundColor: AppColors.surface,
                      textAlign: TextAlign.center,
                      textStyle: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    viewHeaderHeight: 40,
                    viewHeaderStyle: const ViewHeaderStyle(
                      backgroundColor: AppColors.surface,
                      dayTextStyle: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      dateTextStyle: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    showDatePickerButton: true,
                    showNavigationArrow: true,
                    allowDragAndDrop: true,
                    allowAppointmentResize: true,
                    showCurrentTimeIndicator: true,
                    appointmentTimeTextFormat: 'h:mm a',
                    appointmentTextStyle: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    appointmentBuilder: _buildAppointment,
                    todayHighlightColor: AppColors.primary,
                    monthViewSettings: MonthViewSettings(
                      dayFormat: 'EEE',
                      numberOfWeeksInView: 6,
                      appointmentDisplayCount: 3,
                      appointmentDisplayMode:
                          MonthAppointmentDisplayMode.appointment,
                      showAgenda: true,
                      showTrailingAndLeadingDates: true,
                      monthCellStyle: const MonthCellStyle(
                        backgroundColor: AppColors.surface,
                        todayBackgroundColor: AppColors.surface,
                        textStyle: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        leadingDatesTextStyle: TextStyle(
                          color: AppColors.disabled,
                          fontSize: 13,
                        ),
                        trailingDatesTextStyle: TextStyle(
                          color: AppColors.disabled,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    onTap: _handleCalendarTap,
                    onLongPress: _handleCalendarLongPress,
                    onViewChanged: _handleViewChanged,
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

  Widget _buildAppointment(
    BuildContext context,
    CalendarAppointmentDetails details,
  ) {
    if (details.isMoreAppointmentRegion) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        child: Text(
          '+${details.appointments.length} more',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    final appointment = _firstAppointment(details.appointments.toList());
    if (appointment == null) return const SizedBox.shrink();

    final isTask = _isTaskAppointment(appointment);
    final accent = isTask ? AppColors.primary : AppColors.secondary;
    final fill = isTask
        ? AppColors.primarySubtle
        : AppColors.secondary.withValues(alpha: 0.14);
    final isCompactAppointment =
        details.bounds.width < 120 ||
        (_calendarView == CalendarView.month && details.bounds.height < 44);
    final localizations = MaterialLocalizations.of(context);
    final timeLabel =
        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(appointment.startTime))}'
        '–${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(appointment.endTime))}';

    if (isCompactAppointment) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(isTask ? 3 : 12),
          border: Border(left: BorderSide(color: accent, width: 2)),
        ),
        child: Text(
          appointment.subject,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppRadii.control),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: accent,
              shape: isTask ? BoxShape.rectangle : BoxShape.circle,
              borderRadius: isTask ? BorderRadius.circular(1) : null,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  appointment.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$timeLabel · ${isTask ? 'Task' : 'Event'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedDateSummary extends StatelessWidget {
  const _SelectedDateSummary({
    required this.date,
    required this.taskCount,
    required this.eventCount,
  });

  final DateTime date;
  final int taskCount;
  final int eventCount;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final isToday = _isSameDay(date, DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          isToday ? 'TODAY' : 'SELECTED DAY',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Text(
              '${date.day}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    localizations.formatMonthYear(date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '$eventCount ${eventCount == 1 ? 'event' : 'events'} · '
                    '$taskCount ${taskCount == 1 ? 'task' : 'tasks'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CalendarViewMenu extends StatelessWidget {
  const _CalendarViewMenu({
    required this.selectedView,
    required this.onSelected,
  });

  final CalendarView selectedView;
  final ValueChanged<CalendarView> onSelected;

  @override
  Widget build(BuildContext context) => PopupMenuButton<CalendarView>(
    key: const Key('calendar-view-menu'),
    tooltip: 'Choose calendar view',
    onSelected: onSelected,
    itemBuilder: (context) => [
      for (final view in _calendarViews)
        PopupMenuItem(
          value: view,
          child: Row(
            children: [
              Expanded(child: Text(_calendarViewLabel(view))),
              if (view == selectedView)
                const AppIcon(
                  AppIcons.check,
                  color: AppColors.primary,
                  size: 18,
                ),
            ],
          ),
        ),
    ],
    child: Container(
      height: 48,
      constraints: const BoxConstraints(minWidth: 96),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _calendarViewLabel(selectedView),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: AppSpacing.xxs),
          const AppIcon(
            AppIcons.chevronDown,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    ),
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

bool _matchesFilter(Appointment appointment, _CalendarFilter filter) =>
    switch (filter) {
      _CalendarFilter.all => true,
      _CalendarFilter.tasks => _isTaskAppointment(appointment),
      _CalendarFilter.events => !_isTaskAppointment(appointment),
    };

bool _isTaskAppointment(Appointment appointment) =>
    appointment.id?.toString().startsWith('task:') ?? false;

bool _appointmentOccursOn(Appointment appointment, DateTime date) {
  final startOfDay = _dateOnly(date);
  final startOfNextDay = startOfDay.add(const Duration(days: 1));
  return appointment.startTime.isBefore(startOfNextDay) &&
      appointment.endTime.isAfter(startOfDay);
}

bool _isSameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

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

enum _CalendarFilter { all, tasks, events }

List<CalendarView> get _calendarViews =>
    _TaskCalendarScreenState._calendarViews;

String _calendarViewLabel(CalendarView view) => switch (view) {
  CalendarView.month => 'Month',
  CalendarView.week => 'Week',
  CalendarView.workWeek => 'Work week',
  CalendarView.day => 'Day',
  CalendarView.schedule => 'Schedule',
  CalendarView.timelineWeek => 'Timeline week',
  CalendarView.timelineWorkWeek => 'Timeline work week',
  CalendarView.timelineDay => 'Timeline day',
  CalendarView.timelineMonth => 'Timeline month',
};

String _durationLabel(int minutes) => switch (minutes) {
  60 => '1 hour',
  90 => '1 hour 30 minutes',
  120 => '2 hours',
  _ => '$minutes minutes',
};

DateTime? _parseDate(String? value) {
  final parsed = value == null ? null : DateTime.tryParse(value);
  return parsed == null ? null : _dateOnly(parsed);
}
