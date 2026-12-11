import 'package:material_ui/material_ui.dart';

import 'tasks_controller.dart';

void setTaskCompletionWithUndo({
  required BuildContext context,
  required TasksController controller,
  required TaskItem task,
  required bool isCompleted,
}) {
  controller.setCompleted(task.id, isCompleted);

  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          '${isCompleted ? 'Completed' : 'Reopened'}: ${task.title}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => controller.setCompleted(task.id, !isCompleted),
        ),
      ),
    );
}
