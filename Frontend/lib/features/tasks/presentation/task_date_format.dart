import 'package:material_ui/material_ui.dart';

String formatTaskDateLabel(DateTime date, MaterialLocalizations localizations) {
  final fullDate = localizations.formatFullDate(date);
  final weekdaySeparator = fullDate.indexOf(',');
  final monthAndDay = localizations.formatShortMonthDay(date);
  if (weekdaySeparator < 0) return monthAndDay;

  final weekday = fullDate.substring(0, weekdaySeparator);
  return '$weekday, $monthAndDay';
}
