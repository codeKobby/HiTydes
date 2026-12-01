import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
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
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          children: [
            const _HomeHeader(),
            const SizedBox(height: AppSpacing.xl),
            Text(
              isToday ? 'Today' : localizations.formatFullDate(selectedDate),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const _WeekCalendar(),
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'Daily overview',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.md),
            const _DailyOverview(),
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
            fontSize: 26,
            letterSpacing: -0.6,
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Notifications',
          onPressed: () => context.push('/notifications'),
          iconSize: 30,
          visualDensity: VisualDensity.standard,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 52, height: 52),
          color: AppColors.textSecondary,
          icon: const Icon(Icons.notifications_rounded),
        ),
        IconButton.filled(
          tooltip: 'Needs your input',
          onPressed: () => context.push('/needs-input'),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.surface,
          ),
          iconSize: 28,
          visualDensity: VisualDensity.standard,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 52, height: 52),
          icon: const Icon(Icons.assignment_late_rounded),
        ),
        IconButton(
          tooltip: 'Profile',
          onPressed: () => context.push('/profile'),
          iconSize: 30,
          visualDensity: VisualDensity.standard,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 52, height: 52),
          color: AppColors.textPrimary,
          icon: const Icon(Icons.person_rounded),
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

    Future<void> openDatePicker() async {
      final date = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100),
      );
      if (date != null) dateController.select(date);
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Tooltip(
                message: 'Choose a date',
                child: TextButton(
                  key: const Key('open-date-picker'),
                  onPressed: openDatePicker,
                  style: TextButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    foregroundColor: AppColors.textPrimary,
                    minimumSize: const Size(0, 48),
                    padding: EdgeInsets.zero,
                  ),
                  child: Text(
                    'Week of ${localizations.formatMediumDate(weekStart)}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
            if (!isToday)
              TextButton(
                key: const Key('return-to-today'),
                onPressed: dateController.goToToday,
                child: const Text('Today'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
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
        ),
      ],
    );
  }
}

class _DailyOverview extends StatelessWidget {
  const _DailyOverview();

  static const _items = [
    _OverviewItem(label: 'Scheduled', count: 0),
    _OverviewItem(label: 'Anytime', count: 0),
    _OverviewItem(label: 'Completed', count: 0),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < _items.length; index++) ...[
          if (index > 0) const SizedBox(width: AppSpacing.xs),
          Expanded(child: _OverviewCard(item: _items[index])),
        ],
      ],
    );
  }
}

class _OverviewItem {
  const _OverviewItem({required this.label, required this.count});

  final String label;
  final int count;
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.item});

  final _OverviewItem item;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${item.label}, ${item.count} tasks',
      child: ExcludeSemantics(
        child: Container(
          key: ValueKey('overview-${item.label.toLowerCase()}'),
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.surface),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${item.count}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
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
    final color = selected ? AppColors.surface : AppColors.textSecondary;

    return Semantics(
      label: localizations.formatFullDate(date),
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : Colors.transparent,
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
                    color: selected ? AppColors.surface : AppColors.textPrimary,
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
    return Column(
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
              child: const Icon(
                Icons.event_note_rounded,
                size: 28,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nothing planned yet',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    "Your day is open. When you have commitments, they'll appear here.",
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
          icon: const Icon(Icons.checklist_rounded, size: 24),
          label: const Text('View tasks'),
        ),
      ],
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
