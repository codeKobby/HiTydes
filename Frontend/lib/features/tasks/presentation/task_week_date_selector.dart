import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

import '../../../core/theme/app_tokens.dart';
import 'task_date_format.dart';

class TaskWeekDateSelector extends StatelessWidget {
  const TaskWeekDateSelector({
    required this.selectedDate,
    required this.onDateSelected,
    required this.onWeekShift,
    super.key,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<int> onWeekShift;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final weekStart = _startOfWeek(
      selectedDate,
      localizations.firstDayOfWeekIndex,
    );

    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: 'Previous week'): () => onWeekShift(-1),
        CustomSemanticsAction(label: 'Next week'): () => onWeekShift(1),
      },
      child: GestureDetector(
        key: const Key('tasks-week-days'),
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity;
          if (velocity == null || velocity == 0) return;
          onWeekShift(velocity > 0 ? -1 : 1);
        },
        child: Row(
          children: [
            for (var offset = 0; offset < 7; offset++)
              Expanded(
                child: _TaskWeekdayButton(
                  date: weekStart.add(Duration(days: offset)),
                  selected: isSameTaskDate(
                    weekStart.add(Duration(days: offset)),
                    selectedDate,
                  ),
                  onPressed: onDateSelected,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TaskWeekdayButton extends StatelessWidget {
  const _TaskWeekdayButton({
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
    final isToday = isSameTaskDate(date, DateTime.now());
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
          key: ValueKey('tasks-day-${taskDateKey(date)}'),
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
                      color: selected ? AppColors.surface : foregroundColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    date.day.toString(),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: selected
                          ? AppColors.surface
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

DateTime _startOfWeek(DateTime date, int firstDayOfWeekIndex) {
  final firstWeekday = firstDayOfWeekIndex == 0
      ? DateTime.sunday
      : firstDayOfWeekIndex;
  final daysSinceWeekStart = (date.weekday - firstWeekday + 7) % 7;
  return DateTime(date.year, date.month, date.day - daysSinceWeekStart);
}

String _weekdayShortLabel(DateTime date, MaterialLocalizations localizations) {
  final weekday = localizations.formatFullDate(date).split(',').first.trim();
  return weekday.length <= 3 ? weekday : weekday.substring(0, 3);
}
