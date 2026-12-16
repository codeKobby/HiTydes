import 'package:material_ui/material_ui.dart';
import 'package:hitydes/core/icons/app_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_empty_state_illustration.dart';
import 'task_date_format.dart';
import 'task_week_date_selector.dart';
import 'task_completion_feedback.dart';
import 'tasks_controller.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({this.filter, this.date, this.completedOn, super.key});

  final String? filter;
  final String? date;
  final String? completedOn;

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  late TaskFilter _filter;
  late DateTime _selectedDate;
  DateTime? _completedOn;
  _TaskSort _sort = _TaskSort.time;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filter = TaskFilter.fromQuery(widget.filter);
    _completedOn = parseTaskDate(widget.completedOn);
    _selectedDate =
        parseTaskDate(widget.date) ??
        _completedOn ??
        taskDateOnly(DateTime.now());
  }

  @override
  void didUpdateWidget(covariant TasksScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filter != widget.filter ||
        oldWidget.date != widget.date ||
        oldWidget.completedOn != widget.completedOn) {
      _filter = TaskFilter.fromQuery(widget.filter);
      _completedOn = parseTaskDate(widget.completedOn);
      _selectedDate =
          parseTaskDate(widget.date) ??
          _completedOn ??
          taskDateOnly(DateTime.now());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _editTask([TaskItem? task]) async {
    final draft = await showDialog<_TaskDraft>(
      context: context,
      builder: (context) => _TaskEditorDialog(task: task),
    );
    if (draft == null || !mounted) return;

    final controller = ref.read(tasksProvider.notifier);
    if (task == null) {
      controller.add(title: draft.title, scheduledAt: draft.scheduledAt);
    } else {
      controller.update(
        task.id,
        title: draft.title,
        scheduledAt: draft.scheduledAt,
      );
    }

    setState(() {
      _filter = task?.isCompleted == true
          ? TaskFilter.completed
          : TaskFilter.all;
      _completedOn = null;
      if (draft.scheduledAt != null) {
        _selectedDate = taskDateOnly(draft.scheduledAt!);
      }
    });
    _syncRoute();
  }

  Future<void> _deleteTask(TaskItem task) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text('“${task.title}” will be removed from this session.'),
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
    if (shouldDelete == true && mounted) {
      ref.read(tasksProvider.notifier).remove(task.id);
    }
  }

  void _selectFilter(TaskFilter filter) {
    setState(() {
      _filter = filter;
      if (filter != TaskFilter.completed) _completedOn = null;
    });
    _syncRoute();
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = taskDateOnly(date);
      if (_completedOn != null) _completedOn = _selectedDate;
    });
    _syncRoute();
  }

  void _shiftWeek(int direction) {
    _selectDate(_selectedDate.add(Duration(days: direction * 7)));
  }

  void _showAllCompleted() {
    setState(() => _completedOn = null);
    _syncRoute();
  }

  void _syncRoute() {
    final completedDate = _completedOn == null
        ? ''
        : '&completedOn=${taskDateKey(_completedOn!)}';
    context.go(
      '/tasks?filter=${_filter.name}&date=${taskDateKey(_selectedDate)}$completedDate',
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    final matchingTasks = _matchingTasks(tasks);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: tasks.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.only(right: AppSpacing.md),
              child: SizedBox(
                width: 64,
                height: 64,
                child: FloatingActionButton(
                  key: const Key('add-task-fab'),
                  tooltip: 'Add task',
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.surface,
                  elevation: 4,
                  shape: const CircleBorder(),
                  onPressed: () => _editTask(),
                  child: const AppIcon(AppIcons.add, size: 30),
                ),
              ),
            ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.contentMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.md,
                  AppSpacing.xl,
                  AppSpacing.sm,
                ),
                child: _TasksHeader(
                  onCalendar: () => context.push(
                    '/tasks/calendar?date=${taskDateKey(_selectedDate)}',
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: const PageStorageKey<String>('tasks-scroll'),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    0,
                    AppSpacing.xl,
                    112,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TaskWeekDateSelector(
                        selectedDate: _selectedDate,
                        onDateSelected: _selectDate,
                        onWeekShift: _shiftWeek,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _TaskSearchField(
                        controller: _searchController,
                        hasQuery: _searchQuery.isNotEmpty,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        onClear: _clearSearch,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _TaskFilters(
                        selected: _filter,
                        counts: _filterCounts(tasks),
                        onSelected: _selectFilter,
                        sort: _sort,
                        onSortChanged: (sort) => setState(() => _sort = sort),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _TaskListPanel(
                        tasks: matchingTasks,
                        filter: _filter,
                        selectedDate: _selectedDate,
                        completedOn: _completedOn,
                        onEdit: _editTask,
                        onDelete: _deleteTask,
                        searchQuery: _searchQuery,
                        onClearSearch: _clearSearch,
                        hasAnyTasks: tasks.isNotEmpty,
                        onCreateTask: () => _editTask(),
                        onViewActiveTasks: () => _selectFilter(TaskFilter.all),
                        onShowAllCompleted: _showAllCompleted,
                        onCompletionChanged: (task, value) =>
                            setTaskCompletionWithUndo(
                              context: context,
                              controller: ref.read(tasksProvider.notifier),
                              task: task,
                              isCompleted: value,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  List<TaskItem> _matchingTasks(List<TaskItem> tasks) {
    final query = _searchQuery.trim().toLowerCase();
    final matching = tasks.where((task) {
      if (query.isNotEmpty && !task.title.toLowerCase().contains(query)) {
        return false;
      }

      return switch (_filter) {
        TaskFilter.all =>
          !task.isCompleted &&
              (task.scheduledAt == null ||
                  isSameTaskDate(task.scheduledAt!, _selectedDate)),
        TaskFilter.scheduled =>
          !task.isCompleted &&
              task.scheduledAt != null &&
              isSameTaskDate(task.scheduledAt!, _selectedDate),
        TaskFilter.anytime => !task.isCompleted && task.scheduledAt == null,
        TaskFilter.completed =>
          task.isCompleted &&
              (_completedOn == null ||
                  (task.completedAt != null &&
                      isSameTaskDate(task.completedAt!, _completedOn!))),
      };
    }).toList();

    matching.sort((first, second) {
      if (_sort == _TaskSort.name) {
        return first.title.toLowerCase().compareTo(second.title.toLowerCase());
      }

      final firstTime = first.scheduledAt;
      final secondTime = second.scheduledAt;
      if (firstTime == null) return secondTime == null ? 0 : 1;
      if (secondTime == null) return -1;
      return firstTime.compareTo(secondTime);
    });
    return matching;
  }

  Map<TaskFilter, int> _filterCounts(List<TaskItem> tasks) {
    final active = tasks.where((task) => !task.isCompleted);
    final anytime = active.where((task) => task.scheduledAt == null).length;
    final scheduled = active
        .where(
          (task) =>
              task.scheduledAt != null &&
              isSameTaskDate(task.scheduledAt!, _selectedDate),
        )
        .length;
    return {
      TaskFilter.all: anytime + scheduled,
      TaskFilter.scheduled: scheduled,
      TaskFilter.anytime: anytime,
      TaskFilter.completed: tasks
          .where(
            (task) =>
                task.isCompleted &&
                (_completedOn == null ||
                    (task.completedAt != null &&
                        isSameTaskDate(task.completedAt!, _completedOn!))),
          )
          .length,
    };
  }
}

class _TasksHeader extends StatelessWidget {
  const _TasksHeader({required this.onCalendar});

  final VoidCallback onCalendar;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'My Tasks',
            key: const Key('tasks-title'),
            style: AppTypography.pageTitle,
          ),
        ),
        Transform.translate(
          offset: const Offset(AppSpacing.xs, 0),
          child: IconButton(
            key: const Key('open-task-calendar'),
            tooltip: 'Calendar',
            onPressed: onCalendar,
            icon: const AppIcon(AppIcons.calendarMonth),
          ),
        ),
      ],
    );
  }
}

class _TaskFilters extends StatelessWidget {
  const _TaskFilters({
    required this.selected,
    required this.counts,
    required this.onSelected,
    required this.sort,
    required this.onSortChanged,
  });

  final TaskFilter selected;
  final Map<TaskFilter, int> counts;
  final ValueChanged<TaskFilter> onSelected;
  final _TaskSort sort;
  final ValueChanged<_TaskSort> onSortChanged;

  static const _filters = [
    TaskFilter.all,
    TaskFilter.scheduled,
    TaskFilter.anytime,
    TaskFilter.completed,
  ];

  @override
  Widget build(BuildContext context) {
    return TooltipVisibility(
      visible: false,
      child: Row(
        children: [
          PopupMenuButton<TaskFilter>(
            key: const Key('task-view-filter'),
            tooltip: 'Choose task view',
            onSelected: onSelected,
            itemBuilder: (context) => [
              for (final filter in _filters)
                PopupMenuItem(
                  value: filter,
                  child: Row(
                    children: [
                      Expanded(child: Text(_filterLabel(filter))),
                      Text('${counts[filter] ?? 0}'),
                    ],
                  ),
                ),
            ],
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppRadii.feature),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _filterLabel(selected),
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 22,
                      minHeight: 22,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: BorderRadius.circular(AppRadii.feature),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${counts[selected] ?? 0}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  const AppIcon(
                    AppIcons.chevronDown,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          PopupMenuButton<_TaskSort>(
            key: const Key('task-sort-menu'),
            tooltip: 'Sort tasks',
            onSelected: onSortChanged,
            itemBuilder: (context) => [
              for (final option in _TaskSort.values)
                PopupMenuItem(value: option, child: Text(_sortLabel(option))),
            ],
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(AppRadii.feature),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(
                    AppIcons.sort,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    _sortLabel(sort),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskSearchField extends StatelessWidget {
  const _TaskSearchField({
    required this.controller,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('task-search'),
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search tasks...',
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        prefixIconConstraints: const BoxConstraints.tightFor(
          width: 48,
          height: 48,
        ),
        prefixIcon: const Center(
          child: AppIcon(
            AppIcons.search,
            size: 18,
            color: AppColors.textSecondary,
          ),
        ),
        suffixIcon: hasQuery
            ? IconButton(
                key: const Key('clear-task-search-field'),
                tooltip: 'Clear search',
                onPressed: onClear,
                icon: const AppIcon(AppIcons.close),
              )
            : null,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }
}

class _TaskListPanel extends StatelessWidget {
  const _TaskListPanel({
    required this.tasks,
    required this.filter,
    required this.selectedDate,
    required this.completedOn,
    required this.onEdit,
    required this.onDelete,
    required this.searchQuery,
    required this.onClearSearch,
    required this.hasAnyTasks,
    required this.onCreateTask,
    required this.onViewActiveTasks,
    required this.onShowAllCompleted,
    required this.onCompletionChanged,
  });

  final List<TaskItem> tasks;
  final TaskFilter filter;
  final DateTime selectedDate;
  final DateTime? completedOn;
  final ValueChanged<TaskItem> onEdit;
  final ValueChanged<TaskItem> onDelete;
  final String searchQuery;
  final VoidCallback onClearSearch;
  final bool hasAnyTasks;
  final VoidCallback onCreateTask;
  final VoidCallback onViewActiveTasks;
  final VoidCallback onShowAllCompleted;
  final void Function(TaskItem, bool) onCompletionChanged;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final dateLabel = switch (filter) {
      TaskFilter.all ||
      TaskFilter.scheduled => formatTaskDateLabel(selectedDate, localizations),
      TaskFilter.anytime => 'Anytime tasks',
      TaskFilter.completed =>
        completedOn == null
            ? 'Completed tasks'
            : 'Completed on ${formatTaskDateLabel(completedOn!, localizations)}',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          dateLabel,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (filter == TaskFilter.completed && completedOn != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('show-all-completed-tasks'),
              onPressed: onShowAllCompleted,
              child: const Text('Show all completed'),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        if (tasks.isEmpty)
          _TasksEmptyState(
            filter: filter,
            completedOn: completedOn,
            searchQuery: searchQuery,
            onClearSearch: onClearSearch,
            hasAnyTasks: hasAnyTasks,
            onCreateTask: onCreateTask,
            onViewActiveTasks: onViewActiveTasks,
          )
        else
          Container(
            key: const Key('tasks-list-card'),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadii.surface),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                for (var index = 0; index < tasks.length; index++)
                  _TaskRow(
                    task: tasks[index],
                    selectedDate: selectedDate,
                    isLast: index == tasks.length - 1,
                    onEdit: () => onEdit(tasks[index]),
                    onDelete: () => onDelete(tasks[index]),
                    onCompletionChanged: (value) =>
                        onCompletionChanged(tasks[index], value),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.selectedDate,
    required this.isLast,
    required this.onEdit,
    required this.onDelete,
    required this.onCompletionChanged,
  });

  final TaskItem task;
  final DateTime selectedDate;
  final bool isLast;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onCompletionChanged;

  @override
  Widget build(BuildContext context) {
    final scheduledAt = task.scheduledAt;
    final localizations = MaterialLocalizations.of(context);
    final scheduleLabel = scheduledAt == null
        ? 'Unscheduled'
        : isSameTaskDate(scheduledAt, selectedDate)
        ? localizations.formatTimeOfDay(TimeOfDay.fromDateTime(scheduledAt))
        : '${localizations.formatMediumDate(scheduledAt)} · '
              '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(scheduledAt))}';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                key: ValueKey('task-checkbox-${task.id}'),
                value: task.isCompleted,
                activeColor: AppColors.primary,
                shape: const CircleBorder(),
                side: const BorderSide(color: AppColors.primary, width: 1.6),
                onChanged: (value) => onCompletionChanged(value ?? false),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: _TaskScheduleBadge(
                            label: scheduleLabel,
                            scheduled: scheduledAt != null,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        PopupMenuButton<String>(
                          tooltip: 'Task actions',
                          icon: const AppIcon(AppIcons.more),
                          iconSize: 20,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: 40,
                            height: 40,
                          ),
                          onSelected: (value) {
                            if (value == 'edit') onEdit();
                            if (value == 'delete') onDelete();
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    InkWell(
                      borderRadius: BorderRadius.circular(AppRadii.control),
                      onTap: onEdit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xxs,
                        ),
                        child: Text(
                          task.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: task.isCompleted
                                    ? AppColors.textSecondary
                                    : AppColors.textPrimary,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast) const Divider(height: 1, indent: 64),
      ],
    );
  }
}

class _TaskScheduleBadge extends StatelessWidget {
  const _TaskScheduleBadge({required this.label, required this.scheduled});

  final String label;
  final bool scheduled;

  @override
  Widget build(BuildContext context) {
    final foreground = scheduled ? AppColors.primary : AppColors.textSecondary;
    final background = scheduled
        ? AppColors.primarySubtle
        : AppColors.background;

    return Tooltip(
      message: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 28),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadii.feature),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _TasksEmptyState extends StatelessWidget {
  const _TasksEmptyState({
    required this.filter,
    required this.completedOn,
    required this.searchQuery,
    required this.onClearSearch,
    required this.hasAnyTasks,
    required this.onCreateTask,
    required this.onViewActiveTasks,
  });

  final TaskFilter filter;
  final DateTime? completedOn;
  final String searchQuery;
  final VoidCallback onClearSearch;
  final bool hasAnyTasks;
  final VoidCallback onCreateTask;
  final VoidCallback onViewActiveTasks;

  @override
  Widget build(BuildContext context) {
    final query = searchQuery.trim();
    final hasSearchQuery = query.isNotEmpty;
    final (title, message) = hasSearchQuery
        ? (
            'No tasks match "$query"',
            'Try a different search or clear it to see your tasks.',
          )
        : switch (filter) {
            TaskFilter.all => (
              'No tasks for this date',
              'Scheduled commitments and flexible tasks will appear here.',
            ),
            TaskFilter.scheduled => (
              'Nothing scheduled',
              'Tasks with a date and time will appear here.',
            ),
            TaskFilter.anytime => (
              'No flexible tasks',
              'Tasks without a scheduled time will appear here.',
            ),
            TaskFilter.completed =>
              completedOn == null
                  ? (
                      'No completed tasks yet',
                      'Completed tasks will be collected here.',
                    )
                  : (
                      'Nothing completed on this date',
                      'Tasks completed on this date will appear here.',
                    ),
          };

    AppEmptyStateAction? action;
    if (hasSearchQuery) {
      action = AppEmptyStateAction(
        label: 'Clear search',
        icon: AppIcons.close,
        onPressed: onClearSearch,
        key: const Key('clear-task-search-empty'),
      );
    } else if (filter == TaskFilter.completed) {
      action = AppEmptyStateAction(
        label: 'View active tasks',
        icon: AppIcons.taskList,
        onPressed: onViewActiveTasks,
      );
    } else if (!hasAnyTasks) {
      action = AppEmptyStateAction(
        label: 'Create a task',
        icon: AppIcons.add,
        onPressed: onCreateTask,
      );
    }

    return AppEmptyState(
      key: const Key('tasks-empty-state'),
      illustration: const AppEmptyStateIllustration(
        kind: AppEmptyStateIllustrationKind.tasks,
      ),
      title: title,
      description: message,
      action: action,
    );
  }
}

enum _TaskSort { time, name }

enum _TaskKind { anytime, scheduled }

class _TaskDraft {
  const _TaskDraft({required this.title, required this.scheduledAt});

  final String title;
  final DateTime? scheduledAt;
}

class _TaskEditorDialog extends StatefulWidget {
  const _TaskEditorDialog({this.task});

  final TaskItem? task;

  @override
  State<_TaskEditorDialog> createState() => _TaskEditorDialogState();
}

class _TaskEditorDialogState extends State<_TaskEditorDialog> {
  late final TextEditingController _titleController;
  late _TaskKind _kind;
  DateTime? _scheduledAt;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _scheduledAt = widget.task?.scheduledAt;
    _kind = _scheduledAt == null ? _TaskKind.anytime : _TaskKind.scheduled;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _chooseDateTime() async {
    final initial = _scheduledAt ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;

    setState(() {
      _scheduledAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final canSave =
        _titleController.text.trim().isNotEmpty &&
        (_kind == _TaskKind.anytime || _scheduledAt != null);

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      title: Text(widget.task == null ? 'New task' : 'Edit task'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('new-task-title'),
                controller: _titleController,
                autofocus: true,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Task name',
                  hintText: 'What needs doing?',
                  counterText: '',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<_TaskKind>(
                segments: const [
                  ButtonSegment(
                    value: _TaskKind.anytime,
                    label: Text('Anytime'),
                  ),
                  ButtonSegment(
                    value: _TaskKind.scheduled,
                    label: Text('Schedule'),
                  ),
                ],
                selected: {_kind},
                showSelectedIcon: false,
                onSelectionChanged: (selection) => setState(() {
                  _kind = selection.single;
                }),
              ),
              if (_kind == _TaskKind.scheduled) ...[
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  key: const Key('choose-task-time'),
                  onPressed: _chooseDateTime,
                  icon: const AppIcon(AppIcons.calendar),
                  label: Text(
                    _scheduledAt == null
                        ? 'Choose date and time'
                        : '${localizations.formatMediumDate(_scheduledAt!)} · '
                              '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(_scheduledAt!))}',
                  ),
                ),
                if (_scheduledAt == null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Scheduled tasks need a date and time.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save-task'),
          onPressed: canSave
              ? () => Navigator.pop(
                  context,
                  _TaskDraft(
                    title: _titleController.text.trim(),
                    scheduledAt: _kind == _TaskKind.scheduled
                        ? _scheduledAt
                        : null,
                  ),
                )
              : null,
          child: const Text('Save task'),
        ),
      ],
    );
  }
}

String _filterLabel(TaskFilter filter) => switch (filter) {
  TaskFilter.all => 'Today',
  TaskFilter.scheduled => 'Scheduled',
  TaskFilter.anytime => 'Anytime',
  TaskFilter.completed => 'Completed',
};

String _sortLabel(_TaskSort sort) => switch (sort) {
  _TaskSort.time => 'Time',
  _TaskSort.name => 'Name',
};
