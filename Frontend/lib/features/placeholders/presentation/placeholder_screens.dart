import 'package:material_ui/material_ui.dart';
import 'package:hitydes/core/icons/app_icon.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_empty_state_illustration.dart';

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
      illustrationKind: AppEmptyStateIllustrationKind.tasks,
    );
  }
}

class UtilityPlaceholderScreen extends StatelessWidget {
  const UtilityPlaceholderScreen({
    required this.title,
    required this.message,
    required this.illustrationKind,
    super.key,
  });

  final String title;
  final String message;
  final AppEmptyStateIllustrationKind illustrationKind;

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
      body: _DestinationEmptyState(
        title: title,
        message: message,
        illustrationKind: illustrationKind,
      ),
    );
  }
}

class _DestinationEmptyState extends StatelessWidget {
  const _DestinationEmptyState({
    required this.title,
    required this.message,
    required this.illustrationKind,
  });

  final String title;
  final String message;
  final AppEmptyStateIllustrationKind illustrationKind;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      illustration: AppEmptyStateIllustration(kind: illustrationKind),
      title: title,
      description: message,
    );
  }
}
