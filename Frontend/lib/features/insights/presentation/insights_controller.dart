import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../goals/presentation/goals_controller.dart';
import '../../tasks/presentation/tasks_controller.dart';

final insightsSummaryProvider = Provider<InsightsSummary>((ref) {
  final goals = ref.watch(goalsProvider);
  final tasks = ref.watch(tasksProvider);

  return InsightsSummary(goalCount: goals.length, taskCount: tasks.length);
});

class InsightsSummary {
  const InsightsSummary({required this.goalCount, required this.taskCount});

  final int goalCount;
  final int taskCount;
}
