import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';

class TasksPlaceholderScreen extends StatelessWidget {
  const TasksPlaceholderScreen({this.filter, super.key});

  final String? filter;

  @override
  Widget build(BuildContext context) {
    final title = switch (filter) {
      'scheduled' => 'Scheduled tasks',
      'anytime' => 'Anytime tasks',
      'completed' => 'Completed tasks',
      _ => 'Tasks',
    };

    return _DestinationEmptyState(
      title: title,
      message: 'Task capture and planning will be available in a later slice.',
      icon: Icons.checklist_outlined,
    );
  }
}

class InsightsPlaceholderScreen extends StatelessWidget {
  const InsightsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _DestinationEmptyState(
      title: 'Insights',
      message: 'There are no observations to review yet.',
      icon: Icons.insights_outlined,
    );
  }
}

enum GoalsSection {
  overview('Overview', 'overview'),
  goals('Goals', 'goals'),
  systems('Systems', 'systems');

  const GoalsSection(this.label, this.value);

  final String label;
  final String value;

  static GoalsSection fromValue(String? value) {
    for (final section in GoalsSection.values) {
      if (section.value == value) return section;
    }
    return GoalsSection.overview;
  }
}

class GoalsPlaceholderScreen extends StatelessWidget {
  const GoalsPlaceholderScreen({required this.section, super.key});

  final GoalsSection section;

  @override
  Widget build(BuildContext context) {
    final content = switch (section) {
      GoalsSection.overview => (
        'Your goals and systems will appear here when you add them.',
        Icons.dashboard_outlined,
      ),
      GoalsSection.goals => (
        'Goal management will be available in a later slice.',
        Icons.flag_outlined,
      ),
      GoalsSection.systems => (
        'System management will be available in a later slice.',
        Icons.hub_outlined,
      ),
    };

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          children: [
            Text(
              'Goals and systems',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.xl),
            SegmentedButton<GoalsSection>(
              segments: [
                for (final item in GoalsSection.values)
                  ButtonSegment(value: item, label: Text(item.label)),
              ],
              selected: {section},
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) {
                  context.go('/goals?section=${selection.single.value}');
                }
              },
            ),
            const SizedBox(height: AppSpacing.xxl),
            _DestinationEmptyState(
              title: section.label,
              message: content.$1,
              icon: content.$2,
            ),
          ],
        ),
      ),
    );
  }
}

class UtilityPlaceholderScreen extends StatelessWidget {
  const UtilityPlaceholderScreen({
    required this.title,
    required this.message,
    required this.icon,
    super.key,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(title),
      ),
      body: _DestinationEmptyState(title: title, message: message, icon: icon),
    );
  }
}

class _DestinationEmptyState extends StatelessWidget {
  const _DestinationEmptyState({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 32, color: AppColors.primary),
              const SizedBox(height: AppSpacing.xl),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
