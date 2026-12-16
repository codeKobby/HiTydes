import 'package:material_ui/material_ui.dart';

DateTime taskDateOnly(DateTime date) =>
    DateTime(date.year, date.month, date.day);

bool isSameTaskDate(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

String taskDateKey(DateTime date) =>
    "${date.year.toString().padLeft(4, '0')}-"
    "${date.month.toString().padLeft(2, '0')}-"
    "${date.day.toString().padLeft(2, '0')}";

DateTime? parseTaskDate(String? value) {
  final parsed = value == null ? null : DateTime.tryParse(value);
  return parsed == null ? null : taskDateOnly(parsed);
}

String formatTaskDateLabel(DateTime date, MaterialLocalizations localizations) {
  final fullDate = localizations.formatFullDate(date);
  final weekdaySeparator = fullDate.indexOf(',');
  final monthAndDay = localizations.formatShortMonthDay(date);
  if (weekdaySeparator < 0) return monthAndDay;

  final weekday = fullDate.substring(0, weekdaySeparator);
  return '$weekday, $monthAndDay';
}
