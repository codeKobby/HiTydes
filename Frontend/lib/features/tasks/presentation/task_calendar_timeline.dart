import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import 'task_date_format.dart';
import 'tasks_controller.dart';

class TaskCalendarTimeline extends StatelessWidget {
  const TaskCalendarTimeline({
    required this.selectedDate,
    required this.tasks,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onToday,
    required this.onCompletionChanged,
    super.key,
  });

  final DateTime selectedDate;
  final List<TaskItem> tasks;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final VoidCallback onToday;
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
            IconButton(
              tooltip: 'Previous day',
              onPressed: onPreviousDay,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                formatTaskDateLabel(selectedDate, localizations),
                key: const Key('calendar-timeline-date'),
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              tooltip: 'Next day',
              onPressed: onNextDay,
              icon: const Icon(Icons.chevron_right),
            ),
            TextButton(onPressed: onToday, child: const Text('Today')),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.xl,
          ),
          child: Text(
            '$total ${total == 1 ? 'task' : 'tasks'}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        if (scheduled.isEmpty && anytime.isEmpty)
          const _TimelineEmptyState()
        else ...[
          if (scheduled.isNotEmpty) ...[
            _TimelineSectionHeading(
              label: 'Scheduled',
              key: const Key('calendar-timeline-scheduled'),
            ),
            for (var index = 0; index < scheduled.length; index++)
              _TimelineTaskRow(
                task: scheduled[index],
                timeLabel: localizations.formatTimeOfDay(
                  TimeOfDay.fromDateTime(scheduled[index].scheduledAt!),
                ),
                isLast: index == scheduled.length - 1,
                onCompletionChanged: (value) =>
                    onCompletionChanged(scheduled[index], value),
              ),
          ],
          if (anytime.isNotEmpty) ...[
            if (scheduled.isNotEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Divider(height: 1),
              ),
            _TimelineSectionHeading(
              label: 'Anytime',
              key: const Key('calendar-timeline-anytime'),
            ),
            for (final task in anytime)
              _TimelineTaskRow(
                task: task,
                timeLabel: 'Anytime',
                isLast: identical(task, anytime.last),
                onCompletionChanged: (value) =>
                    onCompletionChanged(task, value),
              ),
          ],
        ],
      ],
    );
  }
}

class _TimelineSectionHeading extends StatelessWidget {
  const _TimelineSectionHeading({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.md,
        bottom: AppSpacing.xs,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _TimelineTaskRow extends StatelessWidget {
  const _TimelineTaskRow({
    required this.task,
    required this.timeLabel,
    required this.isLast,
    required this.onCompletionChanged,
  });

  final TaskItem task;
  final String timeLabel;
  final bool isLast;
  final ValueChanged<bool> onCompletionChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 72,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  timeLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 20,
              child: Column(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(top: AppSpacing.sm),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                      border: Border.all(color: AppColors.primarySubtle),
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 1,
                        margin: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xxs,
                        ),
                        color: AppColors.border,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.input),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Checkbox(
                      key: ValueKey('timeline-task-${task.id}'),
                      value: task.isCompleted,
                      activeColor: AppColors.primary,
                      shape: const CircleBorder(),
                      side: const BorderSide(
                        color: AppColors.primary,
                        width: 1.6,
                      ),
                      onChanged: (value) => onCompletionChanged(value ?? false),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          right: AppSpacing.md,
                          top: AppSpacing.sm,
                          bottom: AppSpacing.sm,
                        ),
                        child: Text(
                          task.title,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineEmptyState extends StatelessWidget {
  const _TimelineEmptyState();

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
            'No tasks on this date',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Scheduled and flexible tasks will appear here.',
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
