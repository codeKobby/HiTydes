import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hitydes/core/icons/app_icon.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import 'goals_controller.dart';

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

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({required this.section, super.key});

  final GoalsSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: ListView(
          key: const PageStorageKey<String>('goals-scroll'),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xl,
          ),
          children: [
            _GoalsHeader(onAdd: () => _editGoal(context, ref)),
            const SizedBox(height: AppSpacing.md),
            _GoalsSectionNavigation(
              selected: section,
              onSelected: (next) => context.go('/goals?section=${next.value}'),
            ),
            const SizedBox(height: AppSpacing.xl),
            switch (section) {
              GoalsSection.overview => _OverviewContent(
                goals: goals,
                onAdd: () => _editGoal(context, ref),
                onEdit: (goal) => _editGoal(context, ref, goal: goal),
                onDelete: (goal) => _confirmDelete(context, ref, goal),
              ),
              GoalsSection.goals => _GoalsContent(
                goals: goals,
                onAdd: () => _editGoal(context, ref),
                onEdit: (goal) => _editGoal(context, ref, goal: goal),
                onDelete: (goal) => _confirmDelete(context, ref, goal),
              ),
              GoalsSection.systems => const _SystemsContent(),
            },
          ],
        ),
      ),
    );
  }
}

class _GoalsHeader extends StatelessWidget {
  const _GoalsHeader({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Goals',
            key: const Key('goals-title'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),
        ),
        FilledButton.icon(
          key: const Key('add-goal-header'),
          onPressed: onAdd,
          icon: const AppIcon(AppIcons.add, size: 20),
          label: const Text('Add goal'),
        ),
      ],
    );
  }
}

class _GoalsSectionNavigation extends StatelessWidget {
  const _GoalsSectionNavigation({
    required this.selected,
    required this.onSelected,
  });

  final GoalsSection selected;
  final ValueChanged<GoalsSection> onSelected;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<GoalsSection>(
      key: const Key('goals-section-navigation'),
      segments: [
        for (final item in GoalsSection.values)
          ButtonSegment(value: item, label: Text(item.label)),
      ],
      selected: {selected},
      showSelectedIcon: false,
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) onSelected(selection.single);
      },
    );
  }
}

class _OverviewContent extends StatelessWidget {
  const _OverviewContent({
    required this.goals,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<GoalItem> goals;
  final VoidCallback onAdd;
  final ValueChanged<GoalItem> onEdit;
  final ValueChanged<GoalItem> onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Goal status',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.sm),
        _StatusSummary(goals: goals),
        const SizedBox(height: AppSpacing.xl),
        _GoalsListSection(
          goals: goals,
          onAdd: onAdd,
          onEdit: onEdit,
          onDelete: onDelete,
        ),
      ],
    );
  }
}

class _GoalsContent extends StatelessWidget {
  const _GoalsContent({
    required this.goals,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<GoalItem> goals;
  final VoidCallback onAdd;
  final ValueChanged<GoalItem> onEdit;
  final ValueChanged<GoalItem> onDelete;

  @override
  Widget build(BuildContext context) {
    return _GoalsListSection(
      goals: goals,
      onAdd: onAdd,
      onEdit: onEdit,
      onDelete: onDelete,
      showDescription: true,
    );
  }
}

class _GoalsListSection extends StatelessWidget {
  const _GoalsListSection({
    required this.goals,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    this.showDescription = false,
  });

  final List<GoalItem> goals;
  final VoidCallback onAdd;
  final ValueChanged<GoalItem> onEdit;
  final ValueChanged<GoalItem> onDelete;
  final bool showDescription;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your goals',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        if (showDescription) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Outcomes you want to move toward. Add detail as it becomes useful.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        if (goals.isEmpty)
          _GoalsEmptyState(onAdd: onAdd)
        else
          for (var index = 0; index < goals.length; index++) ...[
            if (index > 0) const SizedBox(height: AppSpacing.sm),
            _GoalTile(
              goal: goals[index],
              onEdit: () => onEdit(goals[index]),
              onDelete: () => onDelete(goals[index]),
            ),
          ],
      ],
    );
  }
}

class _StatusSummary extends StatelessWidget {
  const _StatusSummary({required this.goals});

  final List<GoalItem> goals;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Wrap(
          spacing: AppSpacing.xl,
          runSpacing: AppSpacing.md,
          children: [
            for (final status in GoalStatus.values)
              _StatusCount(
                status: status,
                count: goals.where((goal) => goal.status == status).length,
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusCount extends StatelessWidget {
  const _StatusCount({required this.status, required this.count});

  final GoalStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 116,
      child: Row(
        children: [
          Expanded(
            child: Text(
              status.label,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          Text(
            count.toString(),
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.goal,
    required this.onEdit,
    required this.onDelete,
  });

  final GoalItem goal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (goal.status) {
      GoalStatus.active => AppColors.primary,
      GoalStatus.paused => AppColors.textSecondary,
      GoalStatus.deferred => AppColors.warning,
      GoalStatus.aspirational => AppColors.secondary,
    };

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.outcome,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (goal.reason != null) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        goal.reason!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(AppRadii.control),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.xxs,
                        ),
                        child: Text(
                          goal.status.label,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_GoalMenuAction>(
                tooltip: 'Goal options',
                onSelected: (action) {
                  switch (action) {
                    case _GoalMenuAction.edit:
                      onEdit();
                    case _GoalMenuAction.delete:
                      onDelete();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _GoalMenuAction.edit,
                    child: Text('Edit goal'),
                  ),
                  PopupMenuItem(
                    value: _GoalMenuAction.delete,
                    child: Text('Delete goal'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _GoalMenuAction { edit, delete }

class _GoalsEmptyState extends StatelessWidget {
  const _GoalsEmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const Key('goals-empty-state'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xxl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(AppRadii.surface),
                  ),
                  child: const SizedBox(
                    width: 56,
                    height: 56,
                    child: AppIcon(
                      AppIcons.flag,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'No goals yet',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Add an outcome you want to work toward. You can define the plan and boundaries as you go.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  key: const Key('create-first-goal'),
                  onPressed: onAdd,
                  icon: const AppIcon(AppIcons.add),
                  label: const Text('Create a goal'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SystemsContent extends StatelessWidget {
  const _SystemsContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Systems',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Working arrangements that support your goals or stand on their own.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          key: const Key('systems-empty-state'),
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: _EmptyMessage(
              icon: AppIcons.hub,
              title: 'No systems yet',
              message:
                  'System creation will be available in a later slice. Systems you create will appear here.',
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final String icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          AppIcon(icon, size: 32, color: AppColors.primary),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

Future<void> _editGoal(
  BuildContext context,
  WidgetRef ref, {
  GoalItem? goal,
}) async {
  final draft = await showModalBottomSheet<_GoalDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _GoalEditorSheet(goal: goal),
  );
  if (draft == null || !context.mounted) return;

  final controller = ref.read(goalsProvider.notifier);
  if (goal == null) {
    controller.add(
      outcome: draft.outcome,
      reason: draft.reason,
      status: draft.status,
    );
  } else {
    controller.update(
      goal.id,
      outcome: draft.outcome,
      reason: draft.reason,
      status: draft.status,
    );
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  WidgetRef ref,
  GoalItem goal,
) async {
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete goal?'),
      content: Text('“${goal.outcome}” will be removed from this session.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (shouldDelete == true && context.mounted) {
    ref.read(goalsProvider.notifier).remove(goal.id);
  }
}

class _GoalDraft {
  const _GoalDraft({
    required this.outcome,
    required this.reason,
    required this.status,
  });

  final String outcome;
  final String? reason;
  final GoalStatus status;
}

class _GoalEditorSheet extends StatefulWidget {
  const _GoalEditorSheet({this.goal});

  final GoalItem? goal;

  @override
  State<_GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends State<_GoalEditorSheet> {
  late final TextEditingController _outcomeController;
  late final TextEditingController _reasonController;
  late GoalStatus _status;

  @override
  void initState() {
    super.initState();
    _outcomeController = TextEditingController(
      text: widget.goal?.outcome ?? '',
    );
    _reasonController = TextEditingController(text: widget.goal?.reason ?? '');
    _status = widget.goal?.status ?? GoalStatus.active;
  }

  @override
  void dispose() {
    _outcomeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _outcomeController.text.trim().isNotEmpty;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppRadii.feature),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              widget.goal == null ? 'Create a goal' : 'Edit goal',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('goal-outcome-field'),
              controller: _outcomeController,
              autofocus: true,
              maxLength: 140,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'What outcome do you want?',
                hintText: 'For example, make more time for reading',
                counterText: '',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const Key('goal-reason-field'),
              controller: _reasonController,
              maxLines: 2,
              maxLength: 240,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Why does it matter? (optional)',
                hintText: 'Add a reason if one comes to mind',
                counterText: '',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<GoalStatus>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: [
                for (final status in GoalStatus.values)
                  DropdownMenuItem(value: status, child: Text(status.label)),
              ],
              onChanged: (status) {
                if (status != null) setState(() => _status = status);
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              key: const Key('save-goal'),
              onPressed: canSave
                  ? () => Navigator.pop(
                      context,
                      _GoalDraft(
                        outcome: _outcomeController.text.trim(),
                        reason: _reasonController.text.trim(),
                        status: _status,
                      ),
                    )
                  : null,
              child: Text(widget.goal == null ? 'Create goal' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
