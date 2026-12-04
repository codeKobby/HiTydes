import 'package:flutter_riverpod/flutter_riverpod.dart';

final goalsProvider = NotifierProvider<GoalsController, List<GoalItem>>(
  GoalsController.new,
);

enum GoalStatus {
  active('Active'),
  paused('Paused'),
  deferred('Deferred'),
  aspirational('Aspirational');

  const GoalStatus(this.label);

  final String label;
}

class GoalItem {
  const GoalItem({
    required this.id,
    required this.outcome,
    this.reason,
    this.status = GoalStatus.active,
  });

  final String id;
  final String outcome;
  final String? reason;
  final GoalStatus status;

  GoalItem copyWith({
    required String outcome,
    required String? reason,
    required GoalStatus status,
  }) => GoalItem(id: id, outcome: outcome, reason: reason, status: status);
}

class GoalsController extends Notifier<List<GoalItem>> {
  var _nextId = 0;

  @override
  List<GoalItem> build() => const [];

  void add({
    required String outcome,
    required String? reason,
    required GoalStatus status,
  }) {
    final normalizedOutcome = outcome.trim();
    if (normalizedOutcome.isEmpty) return;

    final normalizedReason = reason?.trim();
    state = [
      ...state,
      GoalItem(
        id: '${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        outcome: normalizedOutcome,
        reason: normalizedReason == null || normalizedReason.isEmpty
            ? null
            : normalizedReason,
        status: status,
      ),
    ];
  }

  void update(
    String id, {
    required String outcome,
    required String? reason,
    required GoalStatus status,
  }) {
    final normalizedOutcome = outcome.trim();
    if (normalizedOutcome.isEmpty) return;

    final normalizedReason = reason?.trim();
    state = [
      for (final goal in state)
        if (goal.id == id)
          goal.copyWith(
            outcome: normalizedOutcome,
            reason: normalizedReason == null || normalizedReason.isEmpty
                ? null
                : normalizedReason,
            status: status,
          )
        else
          goal,
    ];
  }

  void remove(String id) {
    state = [
      for (final goal in state)
        if (goal.id != id) goal,
    ];
  }
}
