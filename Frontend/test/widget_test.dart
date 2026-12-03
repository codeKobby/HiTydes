import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hitydes/app.dart';
import 'package:hitydes/core/navigation/app_shell.dart';
import 'package:hitydes/core/theme/app_tokens.dart';
import 'package:hitydes/features/home/presentation/selected_home_date_provider.dart';
import 'package:hitydes/features/tasks/presentation/task_calendar_events.dart';
import 'package:hitydes/features/tasks/presentation/tasks_controller.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

void main() {
  testWidgets('Home starts empty and exposes five destinations', (
    tester,
  ) async {
    await _pumpApp(tester, initialDate: DateTime(2026, 11, 27));

    expect(find.text('Hitydes'), findsOneWidget);
    final localizations = MaterialLocalizations.of(
      tester.element(find.byKey(const Key('home-week-days'))),
    );
    expect(find.byKey(const Key('home-week-days')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-day-2026-11-27')), findsOneWidget);
    expect(
      find.text(
        'Activities for ${localizations.formatFullDate(DateTime(2026, 11, 27))}',
      ),
      findsOneWidget,
    );
    expect(find.text('Today'), findsNothing);
    expect(find.textContaining('Week of'), findsNothing);
    expect(find.byKey(const Key('open-date-picker')), findsNothing);
    expect(find.byKey(const Key('home-greeting')), findsOneWidget);
    expect(find.byIcon(Icons.help_outline_rounded), findsOneWidget);
    expect(find.byKey(const Key('home-profile-image')), findsNothing);
    expect(find.byTooltip('Profile'), findsNothing);
    expect(find.text('Your day is open'), findsOneWidget);
    expect(find.text('Scheduled'), findsOneWidget);
    expect(find.text('Anytime'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(3));
    final scheduledCardSize = tester.getSize(
      find.byKey(const ValueKey('overview-scheduled')),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('overview-anytime'))),
      scheduledCardSize,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('overview-completed'))),
      scheduledCardSize,
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('overview-scheduled'))).top,
      lessThan(360),
    );
    expect(find.byKey(const ValueKey('nav-home')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-tasks')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-insights')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-goals')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-settings')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
  });

  testWidgets('Only the primary activities section shows an empty state', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));

    expect(find.text('Your day is open'), findsOneWidget);
    expect(find.text('Needs your attention'), findsNothing);
    expect(find.text('Recent observations'), findsNothing);
    expect(find.text('Active goals'), findsNothing);
    expect(find.byKey(const Key('home-attention-empty')), findsNothing);
    expect(find.byKey(const Key('home-observations-empty')), findsNothing);
    expect(find.byKey(const Key('home-goals-empty')), findsNothing);
  });

  testWidgets('Weekly selector changes the selected day and week', (
    tester,
  ) async {
    await _pumpApp(tester, initialDate: DateTime(2026, 11, 27));
    final localizations = MaterialLocalizations.of(
      tester.element(find.byKey(const Key('home-week-days'))),
    );
    final selectedDate = DateTime(2026, 11, 27);
    final firstWeekday = localizations.firstDayOfWeekIndex == 0
        ? DateTime.sunday
        : localizations.firstDayOfWeekIndex;
    final startOffset = (selectedDate.weekday - firstWeekday + 7) % 7;
    final weekStart = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day - startOffset,
    );

    expect(find.byTooltip('Choose a date'), findsNothing);
    expect(find.byTooltip('Previous week'), findsNothing);
    expect(find.byTooltip('Next week'), findsNothing);
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(find.textContaining('Week of'), findsNothing);

    await tester.tap(find.byKey(ValueKey('home-day-${_dateKey(weekStart)}')));
    await tester.pump();
    expect(
      find.text('Activities for ${localizations.formatFullDate(weekStart)}'),
      findsOneWidget,
    );

    await tester.fling(
      find.byKey(const Key('home-week-days')),
      const Offset(-240, 0),
      900,
    );
    await tester.pumpAndSettle();
    final nextWeekStart = weekStart.add(const Duration(days: 7));
    expect(
      find.byKey(ValueKey('home-day-${_dateKey(nextWeekStart)}')),
      findsOneWidget,
    );
    expect(
      find.text(
        'Activities for ${localizations.formatFullDate(nextWeekStart)}',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Primary destinations navigate and Goals groups Systems', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('nav-insights')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
    expect(
      find.text('There are no observations to review yet.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('nav-goals')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
    expect(find.text('Goals and systems'), findsOneWidget);
    expect(
      find.text('Your goals and systems will appear here when you add them.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Systems'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
    expect(
      find.text('System management will be available in a later slice.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tasks-title')), findsOneWidget);
    expect(find.text('No tasks for this date'), findsOneWidget);
  });

  testWidgets('Tasks starts empty and can capture and complete a task', (
    tester,
  ) async {
    await _pumpApp(tester, initialDate: DateTime(2026, 11, 27));

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tasks-empty-state')), findsOneWidget);
    expect(find.text('No tasks for this date'), findsOneWidget);
    expect(find.text('Plan weekly meals'), findsNothing);

    await tester.tap(find.byKey(const Key('add-task-fab')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('new-task-title')),
      'Plan weekly meals',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-task')));
    await tester.pumpAndSettle();
    expect(find.text('Plan weekly meals'), findsOneWidget);
    expect(find.text('Unscheduled'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-home')));
    await tester.pumpAndSettle();
    expect(find.text('Plan weekly meals'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('overview-anytime')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(Checkbox).first);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.text('Plan weekly meals'), findsNothing);

    await tester.tap(find.byKey(const Key('task-view-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Plan weekly meals'), findsOneWidget);
  });

  testWidgets('Tasks date label uses a short weekday and month', (
    tester,
  ) async {
    await _pumpApp(tester, initialDate: DateTime(2026, 10, 24));

    await tester.tap(find.byKey(const ValueKey('overview-scheduled')));
    await tester.pumpAndSettle();

    expect(find.text('Saturday, Oct 24'), findsOneWidget);
    expect(find.textContaining('2026'), findsNothing);
  });

  testWidgets('Calendar creates tasks and events in Syncfusion views', (
    tester,
  ) async {
    await _pumpApp(tester, initialDate: DateTime(2026, 11, 27));

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('task-syncfusion-calendar')), findsNothing);
    expect(find.byKey(const Key('task-search')), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-task-calendar')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('task-calendar-title')), findsOneWidget);
    expect(find.byType(SfCalendar), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);

    final calendar = tester.widget<SfCalendar>(find.byType(SfCalendar));
    expect(calendar.allowedViews, contains(CalendarView.day));
    expect(calendar.allowedViews, contains(CalendarView.schedule));
    expect(calendar.allowedViews, contains(CalendarView.timelineWeek));
    expect(calendar.allowedViews, contains(CalendarView.timelineMonth));
    expect(calendar.monthViewSettings.showAgenda, isTrue);
    expect(
      calendar.monthViewSettings.appointmentDisplayMode,
      MonthAppointmentDisplayMode.appointment,
    );

    await tester.tap(find.byKey(const Key('calendar-add-task')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('calendar-task-title')),
      'Call the dentist',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-calendar-task')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('New task'), findsNothing);
    expect(
      tester
          .widget<SfCalendar>(find.byType(SfCalendar))
          .dataSource!
          .appointments!
          .cast<Appointment>()
          .any((appointment) => appointment.subject == 'Call the dentist'),
      isTrue,
    );

    await tester.tap(find.byKey(const Key('calendar-add-event')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('calendar-event-title')),
      'Planning session',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-calendar-event')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SfCalendar>(find.byType(SfCalendar))
          .dataSource!
          .appointments!
          .cast<Appointment>()
          .any((appointment) => appointment.subject == 'Planning session'),
      isTrue,
    );

    await tester.tap(find.byTooltip('Back to tasks'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tasks-title')), findsOneWidget);
  });

  testWidgets('Calendar maps tasks and events to Syncfusion appointments', (
    tester,
  ) async {
    final scheduledTask = TaskItem(
      id: 'scheduled-task',
      title: 'Prepare presentation',
      scheduledAt: DateTime(2026, 11, 27, 9),
      durationMinutes: 45,
    );
    final calendarEvent = CalendarEvent(
      id: 'planning-session',
      title: 'Planning session',
      startAt: DateTime(2026, 11, 27, 10),
      endAt: DateTime(2026, 11, 27, 11),
      notes: 'Review the weekly plan.',
    );

    await _pumpApp(
      tester,
      initialDate: DateTime(2026, 11, 27),
      initialEvents: [calendarEvent],
      initialTasks: [
        scheduledTask,
        const TaskItem(id: 'anytime-task', title: 'Read notes'),
        TaskItem(
          id: 'completed-task',
          title: 'Send follow-up',
          scheduledAt: DateTime(2026, 11, 27, 14),
          isCompleted: true,
        ),
      ],
    );

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-task-calendar')));
    await tester.pumpAndSettle();

    final calendar = tester.widget<SfCalendar>(find.byType(SfCalendar));
    final dataSource = calendar.dataSource!;
    expect(dataSource.appointments, hasLength(2));
    final appointments = dataSource.appointments!.cast<Appointment>();
    final taskAppointment = appointments.singleWhere(
      (appointment) => appointment.id == 'task:scheduled-task',
    );
    final eventAppointment = appointments.singleWhere(
      (appointment) => appointment.id == 'event:planning-session',
    );
    expect(taskAppointment.subject, scheduledTask.title);
    expect(taskAppointment.startTime, scheduledTask.scheduledAt);
    expect(taskAppointment.endTime, DateTime(2026, 11, 27, 9, 45));
    expect(taskAppointment.isAllDay, isFalse);
    expect(eventAppointment.subject, calendarEvent.title);
    expect(eventAppointment.startTime, calendarEvent.startAt);
    expect(eventAppointment.endTime, calendarEvent.endAt);
    expect(eventAppointment.color, AppColors.secondary);
  });

  testWidgets('Home header actions open honest placeholder screens', (
    tester,
  ) async {
    await _pumpApp(tester);

    for (final tooltip in ['Notifications', 'Needs your input']) {
      final actionFinder = find
          .ancestor(
            of: find.byTooltip(tooltip),
            matching: find.byType(IconButton),
          )
          .first;
      final action = tester.widget<IconButton>(actionFinder);
      expect(action.iconSize, 24);
      expect(action.style?.backgroundColor?.resolve({}), isNull);
      expect(
        action.style?.foregroundColor?.resolve({}),
        AppColors.textSecondary,
      );
    }

    final needsInputButton = find
        .ancestor(
          of: find.byTooltip('Needs your input'),
          matching: find.byType(IconButton),
        )
        .first;
    final notificationsButton = find
        .ancestor(
          of: find.byTooltip('Notifications'),
          matching: find.byType(IconButton),
        )
        .first;
    final needsInputRect = tester.getRect(needsInputButton);
    final notificationsRect = tester.getRect(notificationsButton);
    expect(notificationsRect.left - needsInputRect.right, AppSpacing.xs);

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('You have no notifications.'), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Needs your input'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing needs your input right now.'), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('nav-settings')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-title')), findsOneWidget);
    expect(find.byKey(const Key('settings-profile-image')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings-profile-entry')));
    await tester.pumpAndSettle();
    expect(
      find.text('Profile details will be available in a later slice.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-title')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
  });

  testWidgets('Navigation adapts between compact and expanded widths', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(
      tester
          .getSize(find.byKey(const Key('app-bottom-navigation')).first)
          .width,
      390,
    );
    expect(
      tester
          .getSize(find.byKey(const PageStorageKey<String>('home-scroll')))
          .width,
      lessThanOrEqualTo(390),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('nav-goals'))).right,
      lessThanOrEqualTo(390),
    );
    expect(
      tester.getRect(find.byKey(const ValueKey('nav-settings'))).right,
      lessThanOrEqualTo(390),
    );
    expect(
      tester.getSize(find.byTooltip('Notifications')).width,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byTooltip('Notifications')).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('nav-target-goals'))).height,
      greaterThanOrEqualTo(48),
    );

    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);
    expect(find.byType(NavigationRail), findsOneWidget);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('Secondary routes do not show primary navigation', (
    tester,
  ) async {
    await _pumpApp(tester);

    final router = GoRouter.of(
      tester.element(find.byKey(const Key('home-greeting'))),
    );

    router.go('/tasks/calendar');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('task-calendar-title')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);

    router.go('/notifications');
    await tester.pumpAndSettle();
    expect(find.text('You have no notifications.'), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);

    router.go('/needs-input');
    await tester.pumpAndSettle();
    expect(find.text('Nothing needs your input right now.'), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);

    router.go('/settings/profile');
    await tester.pumpAndSettle();
    expect(
      find.text('Profile details will be available in a later slice.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);
  });

  testWidgets('Bottom navigation marks the active destination with a top bar', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));

    final navigation = find.byKey(const Key('app-bottom-navigation'));
    final activeIndicator = find.byKey(const Key('nav-active-indicator'));
    final homeTarget = find.byKey(const ValueKey('nav-target-home'));
    expect(activeIndicator, findsOneWidget);
    expect(tester.getSize(activeIndicator), const Size(32, 4));
    expect(tester.getRect(activeIndicator).top, tester.getRect(navigation).top);
    expect(
      tester.getRect(activeIndicator).center.dx,
      tester.getRect(homeTarget).center.dx,
    );

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    final tasksIndicator = find.byKey(const Key('nav-active-indicator'));
    expect(
      tester.getRect(tasksIndicator).center.dx,
      tester.getRect(find.byKey(const ValueKey('nav-target-tasks'))).center.dx,
    );
  });

  testWidgets('Navigation only shows destinations with a shell branch', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppShell(navigationShell: navigationShell),
          branches: [
            for (final path in ['/home', '/tasks', '/insights', '/goals'])
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: path,
                    builder: (context, state) =>
                        Scaffold(body: Center(child: Text(path.substring(1)))),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('nav-settings')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('nav-goals')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('goals'), findsOneWidget);
  });
}

Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  DateTime? initialDate,
  List<TaskItem>? initialTasks,
  List<CalendarEvent>? initialEvents,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (initialDate != null)
          selectedHomeDateProvider.overrideWith(
            () => _FixedSelectedHomeDateNotifier(initialDate),
          ),
        if (initialTasks != null)
          tasksProvider.overrideWith(() => _FixedTasksController(initialTasks)),
        if (initialEvents != null)
          calendarEventsProvider.overrideWith(
            () => _FixedCalendarEventsController(initialEvents),
          ),
      ],
      child: const HitydesApp(),
    ),
  );
  await tester.pumpAndSettle();
}

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

class _FixedSelectedHomeDateNotifier extends SelectedHomeDateNotifier {
  _FixedSelectedHomeDateNotifier(this.initialDate);

  final DateTime initialDate;

  @override
  DateTime build() =>
      DateTime(initialDate.year, initialDate.month, initialDate.day);
}

class _FixedCalendarEventsController extends CalendarEventsController {
  _FixedCalendarEventsController(this.initialEvents);

  final List<CalendarEvent> initialEvents;

  @override
  List<CalendarEvent> build() => initialEvents;
}

class _FixedTasksController extends TasksController {
  _FixedTasksController(this.initialTasks);

  final List<TaskItem> initialTasks;

  @override
  List<TaskItem> build() => initialTasks;
}
