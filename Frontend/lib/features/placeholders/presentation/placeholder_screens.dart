import 'package:material_ui/material_ui.dart';
import 'package:hitydes/core/icons/app_icon.dart';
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
      icon: AppIcons.taskList,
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
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.pop(),
          icon: const AppIcon(AppIcons.back),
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
  final String icon;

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
              AppIcon(icon, size: 32, color: AppColors.primary),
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
