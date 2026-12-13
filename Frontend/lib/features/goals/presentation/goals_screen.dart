import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hitydes/core/icons/app_icon.dart';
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

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({
    required this.section,
    this.openCreateEditor = false,
    super.key,
  });

  final GoalsSection section;
  final bool openCreateEditor;

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  _GoalFilter _filter = _GoalFilter.active;
  _GoalSort _sort = _GoalSort.importance;

  @override
  void initState() {
    super.initState();
    if (widget.openCreateEditor) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openGoalEditor();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final goals = ref.watch(goalsProvider);
    final visibleGoals = _filteredGoals(goals);

    return LayoutBuilder(
      builder: (context, constraints) {
        final contentMaxWidth =
            constraints.maxWidth < AppBreakpoints.expandedNavigation
            ? 430.0
            : AppBreakpoints.contentMaxWidth;
        final width = constraints.maxWidth < contentMaxWidth
            ? constraints.maxWidth
            : contentMaxWidth;

        return Center(
          child: SizedBox(
            width: width,
            child: ListView(
              key: const PageStorageKey<String>('goals-scroll'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              children: [
                _GoalsHeader(
                  title: widget.section == GoalsSection.systems
                      ? 'Systems'
                      : 'Goals',
                  isSystems: widget.section == GoalsSection.systems,
                  onAction: _handleHeaderAction,
                ),
                if (widget.section == GoalsSection.systems) ...[
                  const SizedBox(height: AppSpacing.md),
                  const _SystemsEmptyState(),
                ] else ...[
                  const SizedBox(height: AppSpacing.md),
                  _GoalsSummary(goals: goals),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: AppSpacing.xs,
                    children: [
                      _GoalFilterButton(
                        selected: _filter,
                        goals: goals,
                        onSelected: (filter) =>
                            setState(() => _filter = filter),
                      ),
                      _GoalSortButton(
                        selected: _sort,
                        onSelected: (sort) => setState(() => _sort = sort),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (visibleGoals.isEmpty)
                    _GoalsEmptyCard(filter: _filter, onAdd: _openGoalEditor)
                  else
                    for (
                      var index = 0;
                      index < visibleGoals.length;
                      index++
                    ) ...[
                      if (index > 0) const SizedBox(height: AppSpacing.md),
                      _GoalCard(
                        goal: visibleGoals[index],
                        onEdit: () =>
                            _openGoalEditor(goal: visibleGoals[index]),
                        onViewSystems: _openSystems,
                      ),
                    ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  List<GoalItem> _filteredGoals(List<GoalItem> goals) {
    final filtered = goals
        .where(
          (goal) => switch (_filter) {
            _GoalFilter.all => true,
            _GoalFilter.active => goal.status == GoalStatus.active,
            _GoalFilter.completed => goal.status == GoalStatus.completed,
            _GoalFilter.paused => goal.status == GoalStatus.paused,
            _GoalFilter.deferred => goal.status == GoalStatus.deferred,
            _GoalFilter.aspirational => goal.status == GoalStatus.aspirational,
          },
        )
        .toList();

    filtered.sort((first, second) {
      final importanceOrder = first.importance.index.compareTo(
        second.importance.index,
      );
      if (_sort == _GoalSort.importance && importanceOrder != 0) {
        return importanceOrder;
      }
      return first.outcome.toLowerCase().compareTo(
        second.outcome.toLowerCase(),
      );
    });
    return filtered;
  }

  void _handleHeaderAction(_GoalsHeaderAction action) {
    switch (action) {
      case _GoalsHeaderAction.add:
        _openGoalEditor();
      case _GoalsHeaderAction.goals:
        context.go('/goals?section=goals');
      case _GoalsHeaderAction.systems:
        _openSystems();
    }
  }

  void _openSystems() => context.go('/goals?section=systems');

  Future<void> _openGoalEditor({GoalItem? goal}) async {
    final draft = await showModalBottomSheet<_GoalDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.feature),
        ),
      ),
      builder: (sheetContext) => _GoalEditorSheet(
        goal: goal,
        onDelete: goal == null
            ? null
            : () async {
                final shouldDelete = await _confirmDelete(goal);
                if (!shouldDelete || !mounted) return;
                ref.read(goalsProvider.notifier).remove(goal.id);
                if (sheetContext.mounted) Navigator.pop(sheetContext);
              },
      ),
    );
    if (!mounted) return;

    if (draft == null) {
      if (widget.openCreateEditor) context.go('/goals?section=goals');
      return;
    }

    final controller = ref.read(goalsProvider.notifier);
    if (goal == null) {
      controller.add(
        outcome: draft.outcome,
        reason: draft.reason,
        status: draft.status,
        importance: draft.importance,
        targetDate: draft.targetDate,
      );
    } else {
      controller.update(
        goal.id,
        outcome: draft.outcome,
        reason: draft.reason,
        status: draft.status,
        importance: draft.importance,
        targetDate: draft.targetDate,
      );
    }

    if (widget.openCreateEditor && mounted) {
      context.go('/goals?section=goals');
    }
  }

  Future<bool> _confirmDelete(GoalItem goal) async {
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
    return shouldDelete == true;
  }
}

class _GoalsHeader extends StatelessWidget {
  const _GoalsHeader({
    required this.title,
    required this.isSystems,
    required this.onAction,
  });

  final String title;
  final bool isSystems;
  final ValueChanged<_GoalsHeaderAction> onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          key: const Key('goals-title'),
          style: AppTypography.pageTitle,
        ),
        Transform.translate(
          offset: const Offset(AppSpacing.xs, 0),
          child: PopupMenuButton<_GoalsHeaderAction>(
            key: const Key('goals-header-action'),
            tooltip: 'Goal actions',
            onSelected: onAction,
            icon: AppIcon(isSystems ? AppIcons.flag : AppIcons.hub),
            itemBuilder: (context) => [
              if (!isSystems)
                const PopupMenuItem(
                  value: _GoalsHeaderAction.add,
                  child: Text('Add goal'),
                ),
              PopupMenuItem(
                value: isSystems
                    ? _GoalsHeaderAction.goals
                    : _GoalsHeaderAction.systems,
                child: Text(isSystems ? 'View goals' : 'View systems'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GoalsSummary extends StatelessWidget {
  const _GoalsSummary({required this.goals});

  final List<GoalItem> goals;

  @override
  Widget build(BuildContext context) {
    final active = goals
        .where((goal) => goal.status == GoalStatus.active)
        .length;
    final completed = goals
        .where((goal) => goal.status == GoalStatus.completed)
        .length;

    // Attention signals are not available until system data is connected.
    const needsAttention = 0;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.surface),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: _SummaryMetric(value: active, label: 'Active'),
            ),
            const _SummaryDivider(),
            Expanded(
              child: _SummaryMetric(value: completed, label: 'Completed'),
            ),
            const _SummaryDivider(),
            Expanded(
              child: _SummaryMetric(
                value: needsAttention,
                label: 'Needs Attention',
                dotColor: needsAttention > 0 ? AppColors.warning : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.value,
    required this.label,
    this.dotColor,
  });

  final int value;
  final String label;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Text(
              value.toString(),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _SummaryDivider extends StatelessWidget {
  const _SummaryDivider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 34, color: AppColors.border);
}

enum _GoalFilter {
  active('Active'),
  all('All goals'),
  completed('Completed'),
  paused('Paused'),
  deferred('Deferred'),
  aspirational('Aspirational');

  const _GoalFilter(this.label);

  final String label;

  int count(List<GoalItem> goals) => switch (this) {
    _GoalFilter.active =>
      goals.where((goal) => goal.status == GoalStatus.active).length,
    _GoalFilter.all => goals.length,
    _GoalFilter.completed =>
      goals.where((goal) => goal.status == GoalStatus.completed).length,
    _GoalFilter.paused =>
      goals.where((goal) => goal.status == GoalStatus.paused).length,
    _GoalFilter.deferred =>
      goals.where((goal) => goal.status == GoalStatus.deferred).length,
    _GoalFilter.aspirational =>
      goals.where((goal) => goal.status == GoalStatus.aspirational).length,
  };
}

class _GoalFilterButton extends StatelessWidget {
  const _GoalFilterButton({
    required this.selected,
    required this.goals,
    required this.onSelected,
  });

  final _GoalFilter selected;
  final List<GoalItem> goals;
  final ValueChanged<_GoalFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_GoalFilter>(
      tooltip: 'Filter goals',
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final filter in _GoalFilter.values)
          PopupMenuItem(
            value: filter,
            child: Row(
              children: [
                Expanded(child: Text(filter.label)),
                const SizedBox(width: AppSpacing.md),
                Text(filter.count(goals).toString()),
              ],
            ),
          ),
      ],
      child: _ControlPill(
        key: const Key('goal-filter'),
        children: [
          Text(
            selected.label,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(AppRadii.feature),
            ),
            child: Text(
              selected.count(goals).toString(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Icon(
            Icons.expand_more,
            size: 19,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

enum _GoalSort { importance, name }

class _GoalSortButton extends StatelessWidget {
  const _GoalSortButton({required this.selected, required this.onSelected});

  final _GoalSort selected;
  final ValueChanged<_GoalSort> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_GoalSort>(
      tooltip: 'Sort goals',
      onSelected: onSelected,
      itemBuilder: (context) => const [
        PopupMenuItem(value: _GoalSort.importance, child: Text('Importance')),
        PopupMenuItem(value: _GoalSort.name, child: Text('Name')),
      ],
      child: _ControlPill(
        key: const Key('goal-sort'),
        children: [
          const Icon(Icons.sort, size: 17, color: AppColors.textSecondary),
          Text(
            selected == _GoalSort.importance ? 'Importance' : 'Name',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlPill extends StatelessWidget {
  const _ControlPill({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.feature),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) const SizedBox(width: AppSpacing.xs),
            children[index],
          ],
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.onEdit,
    required this.onViewSystems,
  });

  final GoalItem goal;
  final VoidCallback onEdit;
  final VoidCallback onViewSystems;

  @override
  Widget build(BuildContext context) {
    final statusColors = _statusColors(goal.status);

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.surface),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: statusColors.background,
                      borderRadius: BorderRadius.circular(AppRadii.control),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: AppSpacing.xxs,
                      ),
                      child: Text(
                        goal.status.label,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: statusColors.foreground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    goal.targetDate == null
                        ? 'Ongoing'
                        : _shortDate(goal.targetDate!),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                goal.outcome,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
              if (goal.reason != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  goal.reason!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Milestones not tracked yet',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              const _MilestoneTrack(),
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.border),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onViewSystems,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: const Text('View Systems'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MilestoneTrack extends StatelessWidget {
  const _MilestoneTrack();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'No milestone progress recorded',
      child: Row(
        children: [
          for (var index = 0; index < 4; index++) ...[
            if (index > 0) const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(AppRadii.feature),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GoalsEmptyCard extends StatelessWidget {
  const _GoalsEmptyCard({required this.filter, required this.onAdd});

  final _GoalFilter filter;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final isActive = filter == _GoalFilter.active;

    return Card(
      key: const Key('goals-empty-state'),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.surface),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isActive ? 'No active goals yet' : 'No goals in this view yet',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isActive
                  ? 'Add an outcome you want to work toward. Goals you create will appear here.'
                  : 'Choose another status or add a goal to start your list.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              key: const Key('create-first-goal'),
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Create a goal'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SystemsEmptyState extends StatelessWidget {
  const _SystemsEmptyState();

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const Key('systems-empty-state'),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.surface),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'No systems yet',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Systems that support your goals or stand on their own will appear here.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'System management will be available in a later slice.',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalDraft {
  const _GoalDraft({
    required this.outcome,
    required this.reason,
    required this.status,
    required this.importance,
    required this.targetDate,
  });

  final String outcome;
  final String? reason;
  final GoalStatus status;
  final GoalImportance importance;
  final DateTime? targetDate;
}

class _GoalEditorSheet extends StatefulWidget {
  const _GoalEditorSheet({this.goal, this.onDelete});

  final GoalItem? goal;
  final Future<void> Function()? onDelete;

  @override
  State<_GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends State<_GoalEditorSheet> {
  late final TextEditingController _outcomeController;
  late final TextEditingController _reasonController;
  late GoalStatus _status;
  late GoalImportance _importance;
  DateTime? _targetDate;

  @override
  void initState() {
    super.initState();
    _outcomeController = TextEditingController(
      text: widget.goal?.outcome ?? '',
    );
    _reasonController = TextEditingController(text: widget.goal?.reason ?? '');
    _status = widget.goal?.status ?? GoalStatus.active;
    _importance = widget.goal?.importance ?? GoalImportance.normal;
    _targetDate = widget.goal?.targetDate;
  }

  @override
  void dispose() {
    _outcomeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _chooseTargetDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 20),
      helpText: 'Choose a goal target date',
    );
    if (selected == null || !mounted) return;

    setState(() => _targetDate = selected);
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
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<GoalStatus>(
                    initialValue: _status,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: [
                      for (final status in GoalStatus.values)
                        DropdownMenuItem(
                          value: status,
                          child: Text(status.label),
                        ),
                    ],
                    onChanged: (status) {
                      if (status != null) setState(() => _status = status);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: DropdownButtonFormField<GoalImportance>(
                    initialValue: _importance,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Importance'),
                    items: [
                      for (final importance in GoalImportance.values)
                        DropdownMenuItem(
                          value: importance,
                          child: Text(importance.label),
                        ),
                    ],
                    onChanged: (importance) {
                      if (importance != null) {
                        setState(() => _importance = importance);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              key: const Key('goal-target-date'),
              onPressed: _chooseTargetDate,
              icon: const Icon(Icons.event_outlined),
              label: Text(
                _targetDate == null
                    ? 'Add target date'
                    : _shortDate(_targetDate!),
              ),
            ),
            if (_targetDate != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() => _targetDate = null),
                  child: const Text('Remove target date'),
                ),
              ),
            if (widget.onDelete != null) ...[
              const SizedBox(height: AppSpacing.xs),
              TextButton.icon(
                key: const Key('delete-goal'),
                onPressed: widget.onDelete,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete goal'),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const Key('save-goal'),
              onPressed: canSave
                  ? () => Navigator.pop(
                      context,
                      _GoalDraft(
                        outcome: _outcomeController.text.trim(),
                        reason: _reasonController.text.trim(),
                        status: _status,
                        importance: _importance,
                        targetDate: _targetDate,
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

String _shortDate(DateTime date) =>
    '${_monthAbbreviations[date.month - 1]} ${date.day}';

const _monthAbbreviations = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

({Color background, Color foreground}) _statusColors(GoalStatus status) =>
    switch (status) {
      GoalStatus.active => (
        background: AppColors.primarySubtle,
        foreground: AppColors.primary,
      ),
      GoalStatus.completed => (
        background: AppColors.success.withValues(alpha: 0.12),
        foreground: AppColors.success,
      ),
      GoalStatus.paused => (
        background: AppColors.background,
        foreground: AppColors.textSecondary,
      ),
      GoalStatus.deferred => (
        background: AppColors.warning.withValues(alpha: 0.12),
        foreground: AppColors.warning,
      ),
      GoalStatus.aspirational => (
        background: AppColors.primarySubtle,
        foreground: AppColors.secondary,
      ),
    };

enum _GoalsHeaderAction { add, goals, systems }
