import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' as material_ui;
import 'package:syncfusion_flutter_calendar/calendar.dart';

import '../../../core/theme/app_tokens.dart';
import 'task_calendar_timeline.dart';
import 'task_date_format.dart';
import 'tasks_controller.dart';

class TaskCalendarScreen extends ConsumerStatefulWidget {
  const TaskCalendarScreen({this.date, super.key});

  final String? date;

  @override
  ConsumerState<TaskCalendarScreen> createState() => _TaskCalendarScreenState();
}

class _TaskCalendarScreenState extends ConsumerState<TaskCalendarScreen> {
  late DateTime _selectedDate;
  late DateTime _shownMonth;
  late final CalendarController _calendarController;
  _CalendarView _view = _CalendarView.month;

  @override
  void initState() {
    super.initState();
    _selectedDate = _parseDate(widget.date) ?? _dateOnly(DateTime.now());
    _shownMonth = DateTime(_selectedDate.year, _selectedDate.month);
    _calendarController = CalendarController()
      ..view = CalendarView.month
      ..displayDate = _shownMonth
      ..selectedDate = _selectedDate;
  }

  @override
  void didUpdateWidget(covariant TaskCalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) {
      _selectedDate = _parseDate(widget.date) ?? _dateOnly(DateTime.now());
      _shownMonth = DateTime(_selectedDate.year, _selectedDate.month);
      _calendarController
        ..displayDate = _shownMonth
        ..selectedDate = _selectedDate;
    }
  }

  @override
  void dispose() {
    _calendarController.dispose();
    super.dispose();
  }

  void _selectDate(DateTime date) {
    final selectedDate = _dateOnly(date);
    final shownMonth = DateTime(selectedDate.year, selectedDate.month);
    if (_isSameDay(_selectedDate, selectedDate) && _shownMonth == shownMonth) {
      return;
    }

    setState(() {
      _selectedDate = selectedDate;
      _shownMonth = shownMonth;
    });
    _calendarController
      ..displayDate = shownMonth
      ..selectedDate = selectedDate;
  }

  void _shiftMonth(int amount) {
    final month = DateTime(_shownMonth.year, _shownMonth.month + amount);
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    final day = _selectedDate.day > lastDay ? lastDay : _selectedDate.day;
    setState(() {
      _shownMonth = month;
      _selectedDate = DateTime(month.year, month.month, day);
    });
    _calendarController
      ..displayDate = _shownMonth
      ..selectedDate = _selectedDate;
  }

  void _handleViewChanged(ViewChangedDetails details) {
    if (details.visibleDates.isEmpty) return;

    final anchor = details.visibleDates[details.visibleDates.length ~/ 2];
    final month = DateTime(anchor.year, anchor.month);
    if (month.year == _shownMonth.year && month.month == _shownMonth.month) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          (month.year == _shownMonth.year &&
              month.month == _shownMonth.month)) {
        return;
      }

      final lastDay = DateTime(month.year, month.month + 1, 0).day;
      final day = _selectedDate.day > lastDay ? lastDay : _selectedDate.day;
      final selectedDate = DateTime(month.year, month.month, day);
      setState(() {
        _shownMonth = month;
        _selectedDate = selectedDate;
      });
      _calendarController.selectedDate = selectedDate;
    });
  }

  void _handleDateSelected(DateTime? date) {
    if (date == null) return;

    final selectedDate = _dateOnly(date);
    if (_isSameDay(_selectedDate, selectedDate)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isSameDay(_selectedDate, selectedDate)) return;
      _selectDate(selectedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to tasks',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Task calendar', key: Key('task-calendar-title')),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.contentMaxWidth,
              ),
              child: SingleChildScrollView(
                key: const PageStorageKey<String>('task-calendar-scroll'),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.xxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SegmentedButton<_CalendarView>(
                        key: const Key('calendar-view-mode'),
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: _CalendarView.month,
                            icon: Icon(Icons.calendar_month_outlined),
                            label: Text('Month'),
                          ),
                          ButtonSegment(
                            value: _CalendarView.timeline,
                            icon: Icon(Icons.view_timeline_outlined),
                            label: Text('Timeline'),
                          ),
                        ],
                        selected: {_view},
                        onSelectionChanged: (selection) =>
                            setState(() => _view = selection.first),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_view == _CalendarView.timeline)
                      TaskCalendarTimeline(
                        selectedDate: _selectedDate,
                        tasks: tasks,
                        onPreviousDay: () => _selectDate(
                          _selectedDate.subtract(const Duration(days: 1)),
                        ),
                        onNextDay: () => _selectDate(
                          _selectedDate.add(const Duration(days: 1)),
                        ),
                        onToday: () => _selectDate(DateTime.now()),
                        onCompletionChanged: (task, value) => ref
                            .read(tasksProvider.notifier)
                            .setCompleted(task.id, value),
                      )
                    else if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 416,
                            child: _MonthCalendar(
                              month: _shownMonth,
                              tasks: tasks,
                              controller: _calendarController,
                              onPrevious: () => _shiftMonth(-1),
                              onNext: () => _shiftMonth(1),
                              onToday: () => _selectDate(DateTime.now()),
                              onDateSelected: _handleDateSelected,
                              onViewChanged: _handleViewChanged,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xl),
                          Expanded(
                            child: _CalendarAgenda(
                              selectedDate: _selectedDate,
                              tasks: tasks,
                              onCompletionChanged: (task, value) => ref
                                  .read(tasksProvider.notifier)
                                  .setCompleted(task.id, value),
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _MonthCalendar(
                            month: _shownMonth,
                            tasks: tasks,
                            controller: _calendarController,
                            onPrevious: () => _shiftMonth(-1),
                            onNext: () => _shiftMonth(1),
                            onToday: () => _selectDate(DateTime.now()),
                            onDateSelected: _handleDateSelected,
                            onViewChanged: _handleViewChanged,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          _CalendarAgenda(
                            selectedDate: _selectedDate,
                            tasks: tasks,
                            onCompletionChanged: (task, value) => ref
                                .read(tasksProvider.notifier)
                                .setCompleted(task.id, value),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

enum _CalendarView { month, timeline }

class _MonthCalendar extends StatelessWidget {
  const _MonthCalendar({
    required this.month,
    required this.tasks,
    required this.controller,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    required this.onDateSelected,
    required this.onViewChanged,
  });

  final DateTime month;
  final List<TaskItem> tasks;
  final CalendarController controller;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final ValueChanged<DateTime?> onDateSelected;
  final ValueChanged<ViewChangedDetails> onViewChanged;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final firstDayOfWeek = localizations.firstDayOfWeekIndex == 0
        ? DateTime.sunday
        : localizations.firstDayOfWeekIndex;
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.surface),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: onPrevious,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    localizations.formatMonthYear(month),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: onNext,
                  icon: const Icon(Icons.chevron_right),
                ),
                TextButton(onPressed: onToday, child: const Text('Today')),
              ],
            ),
            SizedBox(
              height: 340,
              child: material_ui.Localizations(
                locale: Localizations.localeOf(context),
                delegates: material_ui.GlobalMaterialLocalizations.delegates,
                child: material_ui.Theme(
                  data: material_ui.ThemeData(
                    useMaterial3: true,
                    colorScheme:
                        material_ui.ColorScheme.fromSeed(
                          seedColor: AppColors.primary,
                          surface: AppColors.surface,
                          brightness: Brightness.light,
                        ).copyWith(
                          primary: AppColors.primary,
                          secondary: AppColors.secondary,
                          onSurface: AppColors.textPrimary,
                          error: AppColors.error,
                        ),
                  ),
                  child: material_ui.Material(
                    color: AppColors.surface,
                    child: SfCalendar(
                      key: const Key('task-month-calendar'),
                      controller: controller,
                      view: CalendarView.month,
                      dataSource: _TaskCalendarDataSource(tasks),
                      firstDayOfWeek: firstDayOfWeek,
                      headerHeight: 0,
                      viewHeaderHeight: 28,
                      cellBorderColor: Colors.transparent,
                      todayHighlightColor: AppColors.primary,
                      todayTextStyle: textTheme.labelMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                      selectionDecoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      viewHeaderStyle: ViewHeaderStyle(
                        dayTextStyle: textTheme.labelSmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      monthViewSettings: MonthViewSettings(
                        dayFormat: 'EEEEE',
                        numberOfWeeksInView: 6,
                        showAgenda: false,
                        showTrailingAndLeadingDates: true,
                        appointmentDisplayMode:
                            MonthAppointmentDisplayMode.indicator,
                        monthCellStyle: MonthCellStyle(
                          backgroundColor: AppColors.surface,
                          todayBackgroundColor: AppColors.surface,
                          textStyle: textTheme.labelMedium?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          leadingDatesTextStyle: textTheme.labelMedium
                              ?.copyWith(color: AppColors.disabled),
                          trailingDatesTextStyle: textTheme.labelMedium
                              ?.copyWith(color: AppColors.disabled),
                        ),
                      ),
                      onSelectionChanged: (details) =>
                          onDateSelected(details.date),
                      onViewChanged: onViewChanged,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCalendarDataSource extends CalendarDataSource<TaskItem> {
  _TaskCalendarDataSource(List<TaskItem> tasks) {
    appointments = tasks
        .where((task) => !task.isCompleted && task.scheduledAt != null)
        .toList(growable: false);
  }

  TaskItem _taskAt(int index) => appointments![index];

  @override
  DateTime getStartTime(int index) => _dateOnly(_taskAt(index).scheduledAt!);

  @override
  DateTime getEndTime(int index) =>
      getStartTime(index).add(const Duration(minutes: 1));

  @override
  String getSubject(int index) => _taskAt(index).title;

  @override
  Color getColor(int index) => AppColors.primary;

  @override
  bool isAllDay(int index) => true;
}

class _CalendarAgenda extends StatelessWidget {
  const _CalendarAgenda({
    required this.selectedDate,
    required this.tasks,
    required this.onCompletionChanged,
  });

  final DateTime selectedDate;
  final List<TaskItem> tasks;
  final void Function(TaskItem, bool) onCompletionChanged;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final scheduled =
        tasks
            .where(
              (task) =>
                  !task.isCompleted &&
                  task.scheduledAt != null &&
                  _isSameDay(task.scheduledAt!, selectedDate),
            )
            .toList()
          ..sort(
            (first, second) =>
                first.scheduledAt!.compareTo(second.scheduledAt!),
          );
    final anytime = tasks
        .where((task) => !task.isCompleted && task.scheduledAt == null)
        .toList();
    final total = scheduled.length + anytime.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Agenda',
                    key: const Key('calendar-agenda-title'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    formatTaskDateLabel(selectedDate, localizations),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '$total ${total == 1 ? 'item' : 'items'}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (total == 0)
          _CalendarAgendaEmptyState()
        else ...[
          if (scheduled.isNotEmpty) ...[
            _AgendaGroup(
              label: 'Scheduled',
              tasks: scheduled,
              onCompletionChanged: onCompletionChanged,
            ),
          ],
          if (scheduled.isNotEmpty && anytime.isNotEmpty)
            const Divider(height: AppSpacing.xl),
          if (anytime.isNotEmpty)
            _AgendaGroup(
              label: 'Anytime',
              tasks: anytime,
              onCompletionChanged: onCompletionChanged,
            ),
        ],
      ],
    );
  }
}

class _AgendaGroup extends StatelessWidget {
  const _AgendaGroup({
    required this.label,
    required this.tasks,
    required this.onCompletionChanged,
  });

  final String label;
  final List<TaskItem> tasks;
  final void Function(TaskItem, bool) onCompletionChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        for (final task in tasks)
          _AgendaTaskRow(
            task: task,
            onCompletionChanged: (value) => onCompletionChanged(task, value),
          ),
      ],
    );
  }
}

class _AgendaTaskRow extends StatelessWidget {
  const _AgendaTaskRow({required this.task, required this.onCompletionChanged});

  final TaskItem task;
  final ValueChanged<bool> onCompletionChanged;

  @override
  Widget build(BuildContext context) {
    final scheduledAt = task.scheduledAt;
    final subtitle = scheduledAt == null
        ? 'Flexible'
        : MaterialLocalizations.of(
            context,
          ).formatTimeOfDay(TimeOfDay.fromDateTime(scheduledAt));

    return Column(
      children: [
        Row(
          children: [
            Checkbox(
              key: ValueKey('calendar-task-${task.id}'),
              value: task.isCompleted,
              activeColor: AppColors.primary,
              shape: const CircleBorder(),
              side: const BorderSide(color: AppColors.primary, width: 1.6),
              onChanged: (value) => onCompletionChanged(value ?? false),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 1, indent: 64),
      ],
    );
  }
}

class _CalendarAgendaEmptyState extends StatelessWidget {
  const _CalendarAgendaEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.surface),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.event_available_outlined,
            size: 30,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Nothing on this date',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Scheduled tasks and flexible tasks will appear here.',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

bool _isSameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime? _parseDate(String? value) {
  final parsed = value == null ? null : DateTime.tryParse(value);
  return parsed == null ? null : _dateOnly(parsed);
}
