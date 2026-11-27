import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import 'selected_home_date_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedHomeDateProvider);
    final isToday = _isSameDay(selectedDate, DateTime.now());
    final localizations = MaterialLocalizations.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: ListView(
          key: const PageStorageKey<String>('home-scroll'),
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            const _HomeHeader(),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              isToday ? 'Today' : localizations.formatFullDate(selectedDate),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.xl),
            const _WeekCalendar(),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              isToday
                  ? "Today's activities"
                  : 'Activities for ${localizations.formatFullDate(selectedDate)}',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.md),
            const _ActivitiesEmptyState(),
          ],
        ),
      ),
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
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => context.push('/notifications'),
          icon: const Icon(Icons.notifications_none_outlined),
        ),
        IconButton(
          tooltip: 'Needs your input',
          onPressed: () => context.push('/needs-input'),
          icon: const Icon(Icons.mark_email_unread_outlined),
        ),
        IconButton(
          tooltip: 'Profile',
          onPressed: () => context.push('/profile'),
          icon: const Icon(Icons.person_outline),
        ),
      ],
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
    final weekStart = _startOfWeek(selectedDate);
    final isToday = _isSameDay(selectedDate, DateTime.now());

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.surface),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Week of ${localizations.formatMediumDate(weekStart)}',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (!isToday)
                TextButton(
                  key: const Key('return-to-today'),
                  onPressed: dateController.goToToday,
                  child: const Text('Today'),
                ),
              IconButton(
                key: const Key('previous-week'),
                tooltip: 'Previous week',
                visualDensity: VisualDensity.compact,
                onPressed: () => dateController.shiftWeek(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                key: const Key('next-week'),
                tooltip: 'Next week',
                visualDensity: VisualDensity.compact,
                onPressed: () => dateController.shiftWeek(1),
                icon: const Icon(Icons.chevron_right),
              ),
              IconButton(
                key: const Key('open-date-picker'),
                tooltip: 'Choose date',
                visualDensity: VisualDensity.compact,
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2100),
                  );
                  if (date != null) dateController.select(date);
                },
                icon: const Icon(Icons.calendar_month_outlined),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          GestureDetector(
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
        ],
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
    final color = selected ? AppColors.primary : AppColors.textSecondary;

    return Semantics(
      label: localizations.formatFullDate(date),
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primarySubtle : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.control),
        child: InkWell(
          key: ValueKey('home-day-${_dateKey(date)}'),
          borderRadius: BorderRadius.circular(AppRadii.control),
          onTap: () => onPressed(date),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.xxs,
            ),
            child: Column(
              children: [
                Text(
                  _weekdayShortLabel(date, localizations),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${date.day}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: selected ? AppColors.primary : AppColors.textPrimary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

class _ActivitiesEmptyState extends StatelessWidget {
  const _ActivitiesEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadii.surface),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.event_available_outlined, color: AppColors.primary),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Nothing planned yet',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            "Your day is open. When you have commitments, they'll appear here.",
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton.icon(
            key: const Key('open-tasks-from-empty'),
            onPressed: () => context.go('/tasks'),
            icon: const Icon(Icons.checklist_outlined),
            label: const Text('View tasks'),
          ),
        ],
      ),
    );
  }
}

DateTime _startOfWeek(DateTime date) =>
    DateTime(date.year, date.month, date.day - (date.weekday - 1));

bool _isSameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

String _weekdayShortLabel(DateTime date, MaterialLocalizations localizations) {
  final weekday = localizations.formatFullDate(date).split(',').first.trim();
  return weekday.length <= 3 ? weekday : weekday.substring(0, 3);
}
