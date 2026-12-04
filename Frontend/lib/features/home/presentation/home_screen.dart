import 'package:material_ui/material_ui.dart';
import 'package:hitydes/core/icons/app_icon.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../tasks/presentation/task_date_format.dart';
import '../../tasks/presentation/tasks_controller.dart';
import 'selected_home_date_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedHomeDateProvider);
    final isToday = _isSameDay(selectedDate, DateTime.now());
    final localizations = MaterialLocalizations.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = ((screenWidth - 308) / 2)
        .clamp(AppSpacing.xxs, AppSpacing.xl)
        .toDouble();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: ListView(
          key: const PageStorageKey<String>('home-scroll'),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            AppSpacing.md,
            horizontalPadding,
            AppSpacing.xl,
          ),
          children: [
            const _HomeHeader(),
            const SizedBox(height: AppSpacing.md),
            _HomeGreeting(selectedDate: selectedDate),
            const SizedBox(height: AppSpacing.xl),
            const _WeekCalendar(),
            const SizedBox(height: AppSpacing.xl),
            const _DailyOverview(),
            const SizedBox(height: AppSpacing.xxl),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isToday
                      ? "Today's activities"
                      : 'Activities for ${formatTaskDateLabel(selectedDate, localizations)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _DailyActivities(selectedDate: selectedDate),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeGreeting extends StatelessWidget {
  const _HomeGreeting({required this.selectedDate});

  final DateTime selectedDate;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _greetingFor(DateTime.now()),
          key: const Key('home-greeting'),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          formatTaskDateLabel(selectedDate, localizations),
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Hitydes',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 22,
            letterSpacing: -0.6,
          ),
        ),
        const Spacer(),
        _HeaderAction(
          tooltip: 'Needs your input',
          onPressed: () => context.push('/needs-input'),
          icon: AppIcons.help,
          iconOffsetX: 4,
        ),
        const SizedBox(width: AppSpacing.xs),
        _HeaderAction(
          tooltip: 'Notifications',
          onPressed: () => context.push('/notifications'),
          icon: AppIcons.notification,
          iconOffsetX: -4,
        ),
      ],
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.tooltip,
    required this.onPressed,
    required this.icon,
    this.iconOffsetX = 0,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final String icon;
  final double iconOffsetX;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 24,
      visualDensity: VisualDensity.standard,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      style: IconButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        shape: const CircleBorder(),
      ),
      icon: Transform.translate(
        offset: Offset(iconOffsetX, 0),
        child: AppIcon(icon),
      ),
    );
  }
}

class _WeekCalendar extends ConsumerWidget {
  const _WeekCalendar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedHomeDateProvider);
    final dateController = ref.read(selectedHomeDateProvider.notifier);
    final localizations = MaterialLocalizations.of(context);
    final weekStart = _startOfWeek(
      selectedDate,
      localizations.firstDayOfWeekIndex,
    );

    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: 'Previous week'): () =>
            dateController.shiftWeek(-1),
        CustomSemanticsAction(label: 'Next week'): () =>
            dateController.shiftWeek(1),
      },
      child: GestureDetector(
        key: const Key('home-week-days'),
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity;
          if (velocity == null || velocity == 0) return;
          dateController.shiftWeek(velocity > 0 ? -1 : 1);
        },
        child: Row(
          children: [
            for (var offset = 0; offset < 7; offset++)
              Expanded(
                child: _WeekdayButton(
                  date: weekStart.add(Duration(days: offset)),
                  selected: _isSameDay(
                    weekStart.add(Duration(days: offset)),
                    selectedDate,
                  ),
                  onPressed: dateController.select,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WeekdayButton extends StatelessWidget {
  const _WeekdayButton({
    required this.date,
    required this.selected,
    required this.onPressed,
  });

  final DateTime date;
  final bool selected;
  final ValueChanged<DateTime> onPressed;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final isToday = _isSameDay(date, DateTime.now());
    final foregroundColor = isToday
        ? AppColors.primary
        : AppColors.textSecondary;

    return Semantics(
      label: localizations.formatFullDate(date),
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.input),
        child: InkWell(
          key: ValueKey('home-day-${_dateKey(date)}'),
          borderRadius: BorderRadius.circular(AppRadii.input),
          onTap: () => onPressed(date),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44, minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.xs,
                horizontal: AppSpacing.xxs,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _weekdayShortLabel(date, localizations),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: selected ? Colors.white : foregroundColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${date.day}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: selected
                          ? Colors.white
                          : isToday
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isToday && !selected
                          ? AppColors.primary
                          : Colors.transparent,
                      shape: BoxShape.circle,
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

class _DailyOverview extends ConsumerWidget {
  const _DailyOverview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    final selectedDate = ref.watch(selectedHomeDateProvider);
    final items = [
      _OverviewItem(
        label: 'Scheduled',
        count: tasks
            .where(
              (task) =>
                  !task.isCompleted &&
                  task.scheduledAt != null &&
                  _isSameDay(task.scheduledAt!, selectedDate),
            )
            .length,
        filter: 'scheduled',
      ),
      _OverviewItem(
        label: 'Anytime',
        count: tasks
            .where((task) => !task.isCompleted && task.scheduledAt == null)
            .length,
        filter: 'anytime',
      ),
      _OverviewItem(
        label: 'Completed',
        count: tasks.where((task) => task.isCompleted).length,
        filter: 'completed',
      ),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < items.length; index++) ...[
          if (index > 0) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _OverviewCard(
              item: items[index],
              selectedDate: selectedDate,
            ),
          ),
        ],
      ],
    );
  }
}

class _OverviewItem {
  const _OverviewItem({
    required this.label,
    required this.count,
    required this.filter,
  });

  final String label;
  final int count;
  final String filter;
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.item, required this.selectedDate});

  final _OverviewItem item;
  final DateTime selectedDate;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${item.label}, ${item.count} tasks',
      button: true,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.surface),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.surface),
            onTap: () => context.go(
              '/tasks?filter=${item.filter}&date=${_dateKey(selectedDate)}',
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 92),
              child: Ink(
                key: ValueKey('overview-${item.label.toLowerCase()}'),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.surface),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '${item.count}',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: Text(
                        item.label,
                        maxLines: 1,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyActivities extends ConsumerWidget {
  const _DailyActivities({required this.selectedDate});

  final DateTime selectedDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider).where((task) => !task.isCompleted);
    final scheduled =
        tasks
            .where(
              (task) =>
                  task.scheduledAt != null &&
                  _isSameDay(task.scheduledAt!, selectedDate),
            )
            .toList()
          ..sort(
            (first, second) =>
                first.scheduledAt!.compareTo(second.scheduledAt!),
          );
    final anytime = tasks.where((task) => task.scheduledAt == null).toList();

    if (scheduled.isEmpty && anytime.isEmpty) {
      return const _ActivitiesEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (scheduled.isNotEmpty) ...[
          _ActivityGroup(label: 'Scheduled', tasks: scheduled),
        ],
        if (scheduled.isNotEmpty && anytime.isNotEmpty)
          const SizedBox(height: AppSpacing.md),
        if (anytime.isNotEmpty)
          _ActivityGroup(label: 'Anytime', tasks: anytime),
      ],
    );
  }
}

class _ActivityGroup extends StatelessWidget {
  const _ActivityGroup({required this.label, required this.tasks});

  final String label;
  final List<TaskItem> tasks;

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
        for (final task in tasks) _ActivityTaskRow(task: task),
      ],
    );
  }
}

class _ActivityTaskRow extends ConsumerWidget {
  const _ActivityTaskRow({required this.task});

  final TaskItem task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheduledAt = task.scheduledAt;
    final subtitle = scheduledAt == null
        ? 'Flexible'
        : MaterialLocalizations.of(
            context,
          ).formatTimeOfDay(TimeOfDay.fromDateTime(scheduledAt));

    return Row(
      children: [
        Checkbox(
          key: ValueKey('home-task-checkbox-${task.id}'),
          value: task.isCompleted,
          onChanged: (value) => ref
              .read(tasksProvider.notifier)
              .setCompleted(task.id, value ?? false),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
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
    );
  }
}

class _ActivitiesEmptyState extends StatelessWidget {
  const _ActivitiesEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.surface),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.primarySubtle,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const AppIcon(
                  AppIcons.calendarMonth,
                  size: 24,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your day is open',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Scheduled commitments and flexible tasks for this date will appear here.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton.icon(
            key: const Key('open-tasks-from-empty'),
            onPressed: () => context.go('/tasks'),
            icon: const AppIcon(AppIcons.taskList, size: 20),
            label: const Text('View tasks'),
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

DateTime _startOfWeek(DateTime date, int firstDayOfWeekIndex) {
  final firstWeekday = firstDayOfWeekIndex == 0
      ? DateTime.sunday
      : firstDayOfWeekIndex;
  final daysSinceWeekStart = (date.weekday - firstWeekday + 7) % 7;
  return DateTime(date.year, date.month, date.day - daysSinceWeekStart);
}

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

String _weekdayShortLabel(DateTime date, MaterialLocalizations localizations) {
  final weekday = localizations.formatFullDate(date).split(',').first.trim();
  return weekday.length <= 3 ? weekday : weekday.substring(0, 3);
}

String _greetingFor(DateTime date) {
  if (date.hour < 12) return 'Good morning';
  if (date.hour < 17) return 'Good afternoon';
  return 'Good evening';
}
