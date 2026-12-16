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
  List<DateTime> _visibleDates = const [];
  bool _viewChangeRebuildScheduled = false;
  _CalendarFilter _filter = _CalendarFilter.all;

  @override
  void initState() {
    super.initState();
    _selectedDate = _dateOnly(_parseDate(widget.date) ?? DateTime.now());
    _calendarView = CalendarView.week;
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
    final visibleDates = details.visibleDates.map(_dateOnly).toList();
    final visibleDatesChanged = !_sameDates(_visibleDates, visibleDates);
    final selectedDateIsVisible = details.visibleDates.any(
      (date) => _isSameDay(date, _selectedDate),
    );
    final visibleDate = selectedDateIsVisible
        ? _selectedDate
        : _dateOnly(
            _calendarController.displayDate ?? details.visibleDates.first,
          );

    final selectedDateChanged = !_isSameDay(_selectedDate, visibleDate);
    final viewChanged = _calendarView != view;
    if (!viewChanged && !selectedDateChanged && !visibleDatesChanged) return;
    if (!selectedDateIsVisible) _calendarController.selectedDate = visibleDate;
    _calendarView = view;
    _selectedDate = visibleDate;
    _visibleDates = visibleDates;
    if (_viewChangeRebuildScheduled) return;
    _viewChangeRebuildScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _viewChangeRebuildScheduled = false;
      setState(() {});
    });
  }

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    _setSelectedDate(date);
  }

  String _calendarPeriodLabel(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    switch (_calendarView) {
      case CalendarView.month:
      case CalendarView.timelineMonth:
        return localizations.formatMonthYear(
          _dateOnly(_calendarController.displayDate ?? _selectedDate),
        );
      case CalendarView.day:
      case CalendarView.timelineDay:
      case CalendarView.schedule:
        return localizations.formatFullDate(_selectedDate);
      case CalendarView.week:
      case CalendarView.workWeek:
      case CalendarView.timelineWeek:
      case CalendarView.timelineWorkWeek:
        final range = _weekRange(context);
        if (range.start.year != range.end.year) {
          return '${localizations.formatMediumDate(range.start)} – '
              '${localizations.formatMediumDate(range.end)}';
        }
        return '${localizations.formatShortMonthDay(range.start)} – '
            '${localizations.formatShortMonthDay(range.end)}';
    }
  }

  ({DateTime start, DateTime end}) _weekRange(BuildContext context) {
    if (_visibleDates.isNotEmpty) {
      final dates = [..._visibleDates]..sort();
      return (start: dates.first, end: dates.last);
    }

    final localizations = MaterialLocalizations.of(context);
    final firstDayOfWeek = localizations.firstDayOfWeekIndex;
    final selectedWeekday = _selectedDate.weekday % 7;
    final daysSinceWeekStart =
        (selectedWeekday - firstDayOfWeek + DateTime.daysPerWeek) %
        DateTime.daysPerWeek;
    var start = _selectedDate.subtract(Duration(days: daysSinceWeekStart));
    final isWorkWeek =
        _calendarView == CalendarView.workWeek ||
        _calendarView == CalendarView.timelineWorkWeek;
    if (isWorkWeek && start.weekday == DateTime.sunday) {
      start = start.add(const Duration(days: 1));
    } else if (isWorkWeek && start.weekday == DateTime.saturday) {
      start = start.add(const Duration(days: 2));
    }
    final end = start.add(Duration(days: isWorkWeek ? 4 : 6));
    return (start: start, end: end);
  }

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
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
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

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    final events = ref.watch(calendarEventsProvider);
    final allAppointments = _buildAppointments(tasks, events);
    final appointments = allAppointments
        .where((appointment) => _matchesFilter(appointment, _filter))
        .toList();
    final firstDayOfWeek = MaterialLocalizations.of(context)
        .firstDayOfWeekIndex;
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
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: AppSpacing.md),
        child: SizedBox(
          width: 64,
          height: 64,
          child: FloatingActionButton(
            key: const Key('calendar-add'),
            tooltip: 'Add task or event',
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.surface,
            elevation: 4,
            shape: const CircleBorder(),
            onPressed: () => _showCreateOptions(_selectedDate),
            child: const AppIcon(AppIcons.add, size: 30),
          ),
        ),
      ),
      body: material_ui.Localizations(
        locale: locale,
        delegates: material_ui.GlobalMaterialLocalizations.delegates,
        child: material_ui.Theme(
          data: material_ui.Theme.of(context)
              .copyWith(colorScheme: colorScheme),
          child: material_ui.Material(
            color: AppColors.surface,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          key: const Key('calendar-date-period'),
                          onPressed: _chooseDate,
                          style: TextButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(40, 48),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            foregroundColor: AppColors.textPrimary,
                          ),
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  _calendarPeriodLabel(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.sectionHeading.copyWith(
                                    fontSize: 16,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.xxs),
                              const AppIcon(
                                AppIcons.chevronDown,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _CalendarFilterMenu(
                        selectedFilter: _filter,
                        onSelected: (filter) =>
                            setState(() => _filter = filter),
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
                    headerHeight: 0,
                    headerStyle: CalendarHeaderStyle(
                      backgroundColor: AppColors.surface,
                      textAlign: TextAlign.start,
                      textStyle: AppTypography.sectionHeading.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    viewHeaderHeight: switch (_calendarView) {
                      CalendarView.week ||
                      CalendarView.workWeek ||
                      CalendarView.day ||
                      CalendarView.timelineWeek ||
                      CalendarView.timelineWorkWeek ||
                      CalendarView.timelineDay => 56,
                      _ => 40,
                    },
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
                    showDatePickerButton: false,
                    showNavigationArrow: false,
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

class _CalendarFilterMenu extends StatelessWidget {
  const _CalendarFilterMenu({
    required this.selectedFilter,
    required this.onSelected,
  });

  final _CalendarFilter selectedFilter;
  final ValueChanged<_CalendarFilter> onSelected;

  @override
  Widget build(BuildContext context) => PopupMenuButton<_CalendarFilter>(
    key: const Key('calendar-filter-menu'),
    tooltip: 'Filter: ${_calendarFilterLabel(selectedFilter)}',
    onSelected: onSelected,
    child: _CalendarControlPill(
      key: const Key('calendar-filter-pill'),
      children: [
        Flexible(
          child: Text(
            _calendarFilterLabel(selectedFilter),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const AppIcon(
          AppIcons.chevronDown,
          size: 18,
          color: AppColors.textSecondary,
        ),
      ],
    ),
    itemBuilder: (context) => [
      for (final filter in _calendarFilters)
        PopupMenuItem(
          value: filter,
          child: Row(
            children: [
              Expanded(child: Text(_calendarFilterLabel(filter))),
              if (filter == selectedFilter)
                const AppIcon(
                  AppIcons.check,
                  color: AppColors.primary,
                  size: 18,
                ),
            ],
          ),
        ),
    ],
  );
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
      for (final view in _primaryCalendarViews)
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
      const PopupMenuDivider(),
      const PopupMenuItem<CalendarView>(
        enabled: false,
        child: Text('More views'),
      ),
      for (final view in _additionalCalendarViews)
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
    child: _CalendarControlPill(
      key: const Key('calendar-view-pill'),
      children: [
        Flexible(
          child: Text(
            _calendarViewLabel(selectedView),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const AppIcon(
          AppIcons.chevronDown,
          size: 18,
          color: AppColors.textSecondary,
        ),
      ],
    ),
  );
}

class _CalendarControlPill extends StatelessWidget {
  const _CalendarControlPill({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 48, maxWidth: 136),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(AppRadii.feature),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < children.length; index++) ...[
          if (index > 0) const SizedBox(width: AppSpacing.xs),
          children[index],
        ],
      ],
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

bool _isSameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

bool _sameDates(List<DateTime> first, List<DateTime> second) {
  if (first.length != second.length) return false;
  for (var index = 0; index < first.length; index++) {
    if (!_isSameDay(first[index], second[index])) return false;
  }
  return true;
}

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

const _calendarFilters = [
  _CalendarFilter.all,
  _CalendarFilter.tasks,
  _CalendarFilter.events,
];

const _primaryCalendarViews = [
  CalendarView.month,
  CalendarView.week,
  CalendarView.day,
  CalendarView.schedule,
];

const _additionalCalendarViews = [
  CalendarView.workWeek,
  CalendarView.timelineWeek,
  CalendarView.timelineWorkWeek,
  CalendarView.timelineDay,
  CalendarView.timelineMonth,
];

String _calendarFilterLabel(_CalendarFilter filter) => switch (filter) {
  _CalendarFilter.all => 'All',
  _CalendarFilter.tasks => 'Tasks',
  _CalendarFilter.events => 'Events',
};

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
