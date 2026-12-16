import 'package:material_ui/material_ui.dart';
import 'package:hitydes/core/icons/app_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_empty_state_illustration.dart';
import '../../tasks/presentation/task_completion_feedback.dart';
import '../../tasks/presentation/task_calendar_events.dart';
import '../../tasks/presentation/task_date_format.dart';
import '../../tasks/presentation/tasks_controller.dart';
import 'home_upcoming_items.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = taskDateOnly(DateTime.now());
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = ((screenWidth - 308) / 2)
        .clamp(AppSpacing.xxs, AppSpacing.xl)
        .toDouble();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                AppSpacing.md,
                horizontalPadding,
                AppSpacing.xs,
              ),
              child: const _HomeHeader(),
            ),
            Expanded(
              child: ListView(
                key: const PageStorageKey<String>('home-scroll'),
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  0,
                  horizontalPadding,
                  AppSpacing.xl,
                ),
                children: [
                  _HomeGreeting(today: today),
                  const SizedBox(height: AppSpacing.xl),
                  _DailyOverview(today: today),
                  const SizedBox(height: AppSpacing.xxl),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Today's activities",
                        style: AppTypography.sectionHeading,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _DailyActivities(today: today),
                    ],
                  ),
                  _UpcomingSection(today: today),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeGreeting extends StatelessWidget {
  const _HomeGreeting({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _greetingFor(DateTime.now()),
          key: const Key('home-greeting'),
          style: AppTypography.homeGreeting,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          formatTaskDateLabel(today, localizations),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.textSecondary),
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
      key: const Key('home-header'),
      children: [
        Text(
          'Hitydes',
          style: AppTypography.brand.copyWith(color: AppColors.textPrimary),
        ),
        const Spacer(),
        Transform.translate(
          offset: const Offset(AppSpacing.xs, 0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _HeaderAction(
                tooltip: 'Needs your input',
                onPressed: () => context.push('/needs-input'),
                icon: AppIcons.help,
              ),
              const SizedBox(width: AppSpacing.xs),
              _HeaderAction(
                tooltip: 'Notifications',
                onPressed: () => context.push('/notifications'),
                icon: AppIcons.notification,
              ),
            ],
          ),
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
  });

  final String tooltip;
  final VoidCallback onPressed;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: AppIcon(icon),
    );
  }
}

class _DailyOverview extends ConsumerWidget {
  const _DailyOverview({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    final items = [
      _OverviewItem(
        label: 'Scheduled',
        count: tasks
            .where(
              (task) =>
                  !task.isCompleted &&
                  task.scheduledAt != null &&
                  isSameTaskDate(task.scheduledAt!, today),
            )
            .length,
        filter: 'scheduled',
      ),
      _OverviewItem(
        label: 'Flexible',
        count: tasks
            .where((task) => !task.isCompleted && task.scheduledAt == null)
            .length,
        filter: 'anytime',
      ),
      _OverviewItem(
        label: 'Completed',
        count: tasks
            .where(
              (task) =>
                  task.isCompleted &&
                  task.completedAt != null &&
                  isSameTaskDate(task.completedAt!, today),
            )
            .length,
        filter: 'completed',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Today',
          key: const Key('home-today'),
          style: AppTypography.sectionHeading,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = 0; index < items.length; index++) ...[
              if (index > 0) const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: _OverviewCard(item: items[index], today: today),
              ),
            ],
          ],
        ),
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
  const _OverviewCard({required this.item, required this.today});

  final _OverviewItem item;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final dateKey = taskDateKey(today);
    final completedDate = item.filter == 'completed'
        ? '&completedOn=$dateKey'
        : '';

    return Semantics(
      label: '${item.label} today, ${item.count} tasks',
      button: true,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.surface),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.surface),
            onTap: () => context.go(
              '/tasks?filter=${item.filter}&date=$dateKey$completedDate',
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
  const _DailyActivities({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider).where((task) => !task.isCompleted);
    final scheduled =
        tasks
            .where(
              (task) =>
                  task.scheduledAt != null &&
                  isSameTaskDate(task.scheduledAt!, today),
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
          _ActivityGroup(label: 'Flexible', tasks: anytime),
      ],
    );
  }
}

class _UpcomingSection extends ConsumerWidget {
  const _UpcomingSection({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = upcomingHomeItems(
      tasks: ref.watch(tasksProvider),
      events: ref.watch(calendarEventsProvider),
      today: today,
    );
    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Coming up', style: AppTypography.sectionHeading),
          const SizedBox(height: AppSpacing.sm),
          for (var index = 0; index < items.length; index++) ...[
            if (index > 0)
              const Divider(height: AppSpacing.xs, color: AppColors.border),
            _UpcomingItemRow(item: items[index]),
          ],
        ],
      ),
    );
  }
}

class _UpcomingItemRow extends StatelessWidget {
  const _UpcomingItemRow({required this.item});

  final HomeUpcomingItem item;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final isTask = item.kind == HomeUpcomingItemKind.task;
    final typeLabel = isTask ? 'Task' : 'Event';
    final dateLabel = formatTaskDateLabel(item.startAt, localizations);
    final timeLabel = item.isAllDay
        ? 'All day'
        : localizations.formatTimeOfDay(TimeOfDay.fromDateTime(item.startAt));
    final accent = isTask ? AppColors.primary : AppColors.secondary;
    final scheduleLabel = '$dateLabel · $timeLabel · $typeLabel';

    return Semantics(
      label: '${item.title}, $scheduleLabel',
      button: true,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.input),
          child: InkWell(
            key: ValueKey('upcoming-${item.kind.name}-${item.id}'),
            borderRadius: BorderRadius.circular(AppRadii.input),
            onTap: () => context.push(
              '/tasks/calendar?date=${taskDateKey(item.startAt)}',
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: AppIcon(
                        isTask ? AppIcons.taskList : AppIcons.calendarMonth,
                        size: 20,
                        color: accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          scheduleLabel,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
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
        : MaterialLocalizations.of(context)
              .formatTimeOfDay(TimeOfDay.fromDateTime(scheduledAt));

    return Row(
      children: [
        Checkbox(
          key: ValueKey('home-task-checkbox-${task.id}'),
          value: task.isCompleted,
          onChanged: (value) => setTaskCompletionWithUndo(
            context: context,
            controller: ref.read(tasksProvider.notifier),
            task: task,
            isCompleted: value ?? false,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textSecondary),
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
    return AppEmptyState(
      illustration: const AppEmptyStateIllustration(
        kind: AppEmptyStateIllustrationKind.calendar,
      ),
      title: 'Your day is open',
      description: 'Scheduled commitments and flexible tasks for today will appear here.',
      action: AppEmptyStateAction(
        label: 'View tasks',
        icon: AppIcons.taskList,
        onPressed: () => context.go('/tasks'),
        key: const Key('open-tasks-from-empty'),
      ),
    );
  }
}

String _greetingFor(DateTime date) {
  if (date.hour < 12) return 'Good morning';
  if (date.hour < 17) return 'Good afternoon';
  return 'Good evening';
}
