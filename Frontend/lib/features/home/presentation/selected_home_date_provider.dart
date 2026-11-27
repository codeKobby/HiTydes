import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedHomeDateProvider =
    NotifierProvider<SelectedHomeDateNotifier, DateTime>(
      SelectedHomeDateNotifier.new,
    );

class SelectedHomeDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => _dateOnly(DateTime.now());

  void select(DateTime date) {
    state = _dateOnly(date);
  }

  void shiftWeek(int amount) {
    state = _dateOnly(state.add(Duration(days: 7 * amount)));
  }

  void goToToday() {
    state = _dateOnly(DateTime.now());
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}
