import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
  _CalendarView _view = _CalendarView.month;

  @override
  void initState() {
    super.initState();
    _selectedDate = _parseDate(widget.date) ?? _dateOnly(DateTime.now());
    _shownMonth = DateTime(_selectedDate.year, _selectedDate.month);
  }

  @override
  void didUpdateWidget(covariant TaskCalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) {
      _selectedDate = _parseDate(widget.date) ?? _dateOnly(DateTime.now());
      _shownMonth = DateTime(_selectedDate.year, _selectedDate.month);
    }
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = _dateOnly(date);
      _shownMonth = DateTime(date.year, date.month);
    });
  }

  void _shiftMonth(int amount) {
    final month = DateTime(_shownMonth.year, _shownMonth.month + amount);
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    final day = _selectedDate.day > lastDay ? lastDay : _selectedDate.day;
    setState(() {
      _shownMonth = month;
      _selectedDate = DateTime(month.year, month.month, day);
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
                              selectedDate: _selectedDate,
                              tasks: tasks,
                              onPrevious: () => _shiftMonth(-1),
                              onNext: () => _shiftMonth(1),
                              onToday: () => _selectDate(DateTime.now()),
                              onDateSelected: _selectDate,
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
                            selectedDate: _selectedDate,
                            tasks: tasks,
                            onPrevious: () => _shiftMonth(-1),
                            onNext: () => _shiftMonth(1),
                            onToday: () => _selectDate(DateTime.now()),
                            onDateSelected: _selectDate,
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
    required this.selectedDate,
    required this.tasks,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
    required this.onDateSelected,
  });

  final DateTime month;
  final DateTime selectedDate;
  final List<TaskItem> tasks;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;
  final ValueChanged<DateTime> onDateSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final firstDayIndex = localizations.firstDayOfWeekIndex;
    final firstOfMonth = DateTime(month.year, month.month);
    final firstOfMonthIndex = firstOfMonth.weekday % 7;
    final offset = (firstOfMonthIndex - firstDayIndex + 7) % 7;
    final gridStart = DateTime(month.year, month.month, 1 - offset);
    final today = _dateOnly(DateTime.now());
    final weekdays = [
      for (var index = 0; index < 7; index++)
        localizations.narrowWeekdays[(firstDayIndex + index) % 7],
    ];
    final scheduledDates = tasks
        .where((task) => !task.isCompleted && task.scheduledAt != null)
        .map((task) => _dateOnly(task.scheduledAt!))
        .toSet();

    return DecoratedBox(
      key: const Key('task-month-calendar'),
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
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                for (final weekday in weekdays)
                  Expanded(
                    child: Center(
                      child: Text(
                        weekday,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 42,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisExtent: 44,
              ),
              itemBuilder: (context, index) {
                final date = gridStart.add(Duration(days: index));
                return _CalendarDay(
                  date: date,
                  inMonth: date.year == month.year && date.month == month.month,
                  selected: _isSameDay(date, selectedDate),
                  isToday: _isSameDay(date, today),
                  hasTasks: scheduledDates.contains(_dateOnly(date)),
                  onPressed: () => onDateSelected(date),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.date,
    required this.inMonth,
    required this.selected,
    required this.isToday,
    required this.hasTasks,
    required this.onPressed,
  });

  final DateTime date;
  final bool inMonth;
  final bool selected;
  final bool isToday;
  final bool hasTasks;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final textColor = selected
        ? Colors.white
        : !inMonth
        ? AppColors.disabled
        : isToday
        ? AppColors.primary
        : AppColors.textPrimary;

    return Semantics(
      label: localizations.formatFullDate(date),
      button: true,
      selected: selected,
      child: Center(
        child: Material(
          color: selected ? AppColors.primary : Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            key: ValueKey('task-day-${_dateKey(date)}'),
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${date.day}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: textColor,
                      fontWeight: selected || isToday
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: hasTasks
                          ? selected
                                ? Colors.white
                                : AppColors.primary
                          : Colors.transparent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
