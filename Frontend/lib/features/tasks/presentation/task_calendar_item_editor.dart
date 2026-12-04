import 'package:material_ui/material_ui.dart';
import 'package:hitydes/core/icons/app_icon.dart';

import '../../../core/theme/app_tokens.dart';
import 'task_calendar_events.dart';
import 'tasks_controller.dart';

class CalendarEventDraft {
  const CalendarEventDraft({
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.notes,
    required this.isAllDay,
  });

  final String title;
  final DateTime startAt;
  final DateTime endAt;
  final String notes;
  final bool isAllDay;
}

Future<CalendarEventDraft?> showCalendarEventEditor(
  BuildContext context, {
  CalendarEvent? event,
  DateTime? initialDate,
}) => showDialog<CalendarEventDraft>(
  context: context,
  builder: (context) =>
      _CalendarEventEditor(event: event, initialDate: initialDate),
);

class _CalendarEventEditor extends StatefulWidget {
  const _CalendarEventEditor({this.event, this.initialDate});

  final CalendarEvent? event;
  final DateTime? initialDate;

  @override
  State<_CalendarEventEditor> createState() => _CalendarEventEditorState();
}

class _CalendarEventEditorState extends State<_CalendarEventEditor> {
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  late DateTime _startAt;
  late DateTime _endAt;
  late bool _isAllDay;

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    final initialStart = _initialStart(widget.initialDate);
    _titleController = TextEditingController(text: event?.title ?? '');
    _notesController = TextEditingController(text: event?.notes ?? '');
    _startAt = event?.startAt ?? initialStart;
    _endAt = event?.endAt ?? initialStart.add(const Duration(hours: 1));
    _isAllDay = event?.isAllDay ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate({required bool forStart}) async {
    final current = forStart ? _startAt : _endAt;
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;

    setState(() {
      final time = forStart ? _startAt : _endAt;
      final selected = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      if (forStart) {
        _startAt = selected;
      } else {
        _endAt = selected;
      }
    });
  }

  Future<void> _chooseTime({required bool forStart}) async {
    final current = forStart ? _startAt : _endAt;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) return;

    setState(() {
      final date = forStart ? _startAt : _endAt;
      final selected = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      if (forStart) {
        _startAt = selected;
      } else {
        _endAt = selected;
      }
    });
  }

  void _toggleAllDay(bool value) {
    setState(() {
      _isAllDay = value;
      if (value) {
        _startAt = DateTime(_startAt.year, _startAt.month, _startAt.day);
        _endAt = DateTime(_endAt.year, _endAt.month, _endAt.day, 23, 59);
        if (!_endAt.isAfter(_startAt)) {
          _endAt = _startAt.add(const Duration(days: 1));
        }
      } else {
        final start = DateTime(_startAt.year, _startAt.month, _startAt.day, 9);
        _startAt = start;
        _endAt = start.add(const Duration(hours: 1));
      }
    });
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty || !_endAt.isAfter(_startAt)) return;

    Navigator.of(context).pop(
      CalendarEventDraft(
        title: title,
        startAt: _startAt,
        endAt: _endAt,
        notes: _notesController.text.trim(),
        isAllDay: _isAllDay,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final canSave =
        _titleController.text.trim().isNotEmpty && _endAt.isAfter(_startAt);

    return AlertDialog(
      title: Text(widget.event == null ? 'New event' : 'Edit event'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('calendar-event-title'),
                controller: _titleController,
                autofocus: true,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Event name',
                  counterText: '',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('All day'),
                value: _isAllDay,
                onChanged: _toggleAllDay,
              ),
              _DateTimeRow(
                label: 'Starts',
                date: _startAt,
                time: TimeOfDay.fromDateTime(_startAt),
                showTime: !_isAllDay,
                onDateTap: () => _chooseDate(forStart: true),
                onTimeTap: () => _chooseTime(forStart: true),
                localizations: localizations,
              ),
              const SizedBox(height: AppSpacing.xs),
              _DateTimeRow(
                label: 'Ends',
                date: _endAt,
                time: TimeOfDay.fromDateTime(_endAt),
                showTime: !_isAllDay,
                onDateTap: () => _chooseDate(forStart: false),
                onTimeTap: () => _chooseTime(forStart: false),
                localizations: localizations,
              ),
              if (!_endAt.isAfter(_startAt)) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'The end must be after the start.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.error),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const Key('calendar-event-notes'),
                controller: _notesController,
                minLines: 2,
                maxLines: 4,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save-calendar-event'),
          onPressed: canSave ? _save : null,
          child: const Text('Save event'),
        ),
      ],
    );
  }
}

class _DateTimeRow extends StatelessWidget {
  const _DateTimeRow({
    required this.label,
    required this.date,
    required this.time,
    required this.showTime,
    required this.onDateTap,
    required this.onTimeTap,
    required this.localizations,
  });

  final String label;
  final DateTime date;
  final TimeOfDay time;
  final bool showTime;
  final VoidCallback onDateTap;
  final VoidCallback onTimeTap;
  final MaterialLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 52,
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              OutlinedButton(
                onPressed: onDateTap,
                child: Text(localizations.formatMediumDate(date)),
              ),
              if (showTime)
                OutlinedButton(
                  onPressed: onTimeTap,
                  child: Text(localizations.formatTimeOfDay(time)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class CalendarTaskDraft {
  const CalendarTaskDraft({
    required this.title,
    required this.scheduledAt,
    required this.durationMinutes,
  });

  final String title;
  final DateTime scheduledAt;
  final int durationMinutes;
}

Future<CalendarTaskDraft?> showCalendarTaskEditor(
  BuildContext context, {
  required DateTime initialDate,
  TaskItem? task,
}) => showDialog<CalendarTaskDraft>(
  context: context,
  builder: (context) =>
      _CalendarTaskEditor(initialDate: initialDate, task: task),
);

class _CalendarTaskEditor extends StatefulWidget {
  const _CalendarTaskEditor({required this.initialDate, this.task});

  final DateTime initialDate;
  final TaskItem? task;

  @override
  State<_CalendarTaskEditor> createState() => _CalendarTaskEditorState();
}

class _CalendarTaskEditorState extends State<_CalendarTaskEditor> {
  late final TextEditingController _titleController;
  late DateTime _scheduledAt;
  var _durationMinutes = TaskItem.defaultDurationMinutes;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _scheduledAt = task?.scheduledAt ?? _initialStart(widget.initialDate);
    _durationMinutes = task?.durationMinutes ?? TaskItem.defaultDurationMinutes;
    _titleController = TextEditingController(text: task?.title ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _chooseDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt),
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

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    Navigator.of(context).pop(
      CalendarTaskDraft(
        title: title,
        scheduledAt: _scheduledAt,
        durationMinutes: _durationMinutes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.task == null ? 'New task' : 'Edit task'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('calendar-task-title'),
                controller: _titleController,
                autofocus: true,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Task name',
                  counterText: '',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                key: const Key('calendar-task-date-time'),
                onPressed: _chooseDateTime,
                icon: const AppIcon(AppIcons.calendar),
                label: Text(
                  '${localizations.formatMediumDate(_scheduledAt)} · '
                  '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(_scheduledAt))}',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<int>(
                initialValue: _durationMinutes,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Duration'),
                items: const [15, 30, 45, 60, 90, 120]
                    .map(
                      (minutes) => DropdownMenuItem(
                        value: minutes,
                        child: Text(_durationLabel(minutes)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _durationMinutes = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save-calendar-task'),
          onPressed: _titleController.text.trim().isEmpty ? null : _save,
          child: const Text('Save task'),
        ),
      ],
    );
  }
}

DateTime _initialStart(DateTime? date) {
  final value = date ?? DateTime.now();
  final hour = value.hour == 0 && value.minute == 0 ? 9 : value.hour;
  return DateTime(value.year, value.month, value.day, hour, value.minute);
}

String _durationLabel(int minutes) => switch (minutes) {
  60 => '1 hour',
  90 => '1 hour 30 minutes',
  120 => '2 hours',
  _ => '$minutes minutes',
};
