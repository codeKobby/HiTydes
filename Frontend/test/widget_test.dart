import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:iconify_flutter_plus/iconify_flutter_plus.dart';
import 'package:iconify_flutter_plus/icons/mingcute.dart';
import 'package:hitydes/app.dart';
import 'package:hitydes/core/icons/app_icon.dart';
import 'package:hitydes/core/navigation/app_shell.dart';
import 'package:hitydes/core/theme/app_tokens.dart';
import 'package:hitydes/features/auth/auth_state.dart';
import 'package:hitydes/features/tasks/presentation/task_calendar_events.dart';
import 'package:hitydes/features/tasks/presentation/task_calendar_screen.dart';
import 'package:hitydes/features/tasks/presentation/task_date_format.dart';
import 'package:hitydes/features/tasks/presentation/tasks_controller.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

void main() {
  testWidgets('AppIcon keeps outlines open and removes canvas paths', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [
            AppIcon(AppIcons.home),
            AppIcon(Mingcute.home_3_line),
            AppIcon(Mingcute.flag_1_line),
          ],
        ),
      ),
    );

    final renderedIcons = tester.widgetList<Iconify>(find.byType(Iconify));
    expect(renderedIcons, hasLength(3));
    expect(renderedIcons.first.icon, contains('stroke="currentColor"'));
    expect(renderedIcons.first.icon, contains('fill="none"'));
    for (final icon in renderedIcons) {
      expect(icon.icon, isNot(contains('d="M0 0h24v24H0z"')));
      expect(icon.icon, isNot(contains('d="M24 0H0v24h24z"')));
      expect(icon.icon, contains('<path'));
    }
  });

  testWidgets('Home starts empty and exposes five destinations', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('Hitydes'), findsNothing);
    final localizations = MaterialLocalizations.of(
      tester.element(find.byKey(const Key('home-today'))),
    );
    expect(find.byKey(const Key('home-week-days')), findsNothing);
    expect(find.byKey(const Key('home-today')), findsOneWidget);
    expect(
      find.text(formatTaskDateLabel(DateTime.now(), localizations)),
      findsOneWidget,
    );
    expect(find.text("Today's activities"), findsOneWidget);
    expect(find.text('Coming up'), findsNothing);
    expect(find.byKey(const Key('home-greeting')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is AppIcon && widget.icon == AppIcons.help,
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('home-profile-image')), findsNothing);
    expect(find.byTooltip('Profile'), findsNothing);
    expect(find.text('Your day is open'), findsOneWidget);
    expect(find.text('Scheduled'), findsOneWidget);
    expect(find.text('Flexible'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(3));
    final scheduledCardSize = tester.getSize(
      find.byKey(const ValueKey('overview-scheduled')),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('overview-flexible'))),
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

  testWidgets('Destination titles and header actions share app styles', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('Hitydes'), findsNothing);
    for (final tooltip in ['Notifications', 'Needs your input']) {
      _expectFlatHeaderAction(tester, find.byTooltip(tooltip));
    }

    Future<void> visitDestination(String navigationKey, Key titleKey) async {
      await tester.tap(find.byKey(ValueKey(navigationKey)));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(titleKey)).style,
        AppTypography.pageTitle,
      );
    }

    await visitDestination('nav-tasks', const Key('tasks-title'));
    _expectFlatHeaderAction(tester, find.byTooltip('Calendar'));
    await visitDestination('nav-insights', const Key('insights-title'));
    await visitDestination('nav-goals', const Key('goals-title'));
    _expectFlatHeaderAction(tester, find.byTooltip('Goal actions'));
    await visitDestination('nav-settings', const Key('settings-title'));
  });

  testWidgets('Primary page headers stay outside their scroll views', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 700));

    _expectHeaderOutsideScrollable(find.byKey(const Key('home-header')));

    for (final destination in [
      ('nav-tasks', const Key('tasks-title')),
      ('nav-insights', const Key('insights-title')),
      ('nav-goals', const Key('goals-title')),
      ('nav-settings', const Key('settings-title')),
    ]) {
      await tester.tap(find.byKey(ValueKey(destination.$1)));
      await tester.pumpAndSettle();
      _expectHeaderOutsideScrollable(find.byKey(destination.$2));
    }
  });

  testWidgets('Shared button and snackbar styles use design tokens', (
    tester,
  ) async {
    await _pumpApp(tester);
    final theme = Theme.of(
      tester.element(find.byKey(const PageStorageKey<String>('home-scroll'))),
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.control),
    );
    final filledStyle = theme.filledButtonTheme.style!;
    final outlinedStyle = theme.outlinedButtonTheme.style!;
    final textStyle = theme.textButtonTheme.style!;
    final iconStyle = theme.iconButtonTheme.style!;

    expect(filledStyle.backgroundColor?.resolve({}), AppColors.primary);
    expect(filledStyle.foregroundColor?.resolve({}), AppColors.surface);
    expect(filledStyle.minimumSize?.resolve({})?.height, 44);
    expect(filledStyle.shape?.resolve({}), controlShape);
    expect(outlinedStyle.foregroundColor?.resolve({}), AppColors.primary);
    expect(outlinedStyle.minimumSize?.resolve({})?.height, 44);
    expect(outlinedStyle.shape?.resolve({}), controlShape);
    expect(textStyle.minimumSize?.resolve({})?.height, 44);
    expect(textStyle.shape?.resolve({}), controlShape);
    expect(iconStyle.backgroundColor?.resolve({}), Colors.transparent);
    expect(iconStyle.iconSize?.resolve({}), 24);
    expect(iconStyle.minimumSize?.resolve({}), const Size.square(48));
    expect(iconStyle.shape?.resolve({}), controlShape);
    expect(theme.snackBarTheme.backgroundColor, AppColors.textPrimary);
    expect(theme.snackBarTheme.shape, controlShape);
  });

  testWidgets('Tasks weekly selector changes the task date and week', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tasks = List.generate(22, (index) {
      final date = DateTime(today.year, today.month, today.day + index - 7);
      return TaskItem(
        id: 'task-${_dateKey(date)}',
        title: 'Scheduled ${_dateKey(date)}',
        scheduledAt: date.add(const Duration(hours: 10)),
      );
    });
    await _pumpApp(tester, initialTasks: tasks);
    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    final selector = find.byKey(const Key('tasks-week-days'));
    final localizations = MaterialLocalizations.of(tester.element(selector));
    final selectedDate = today;
    final firstWeekday = localizations.firstDayOfWeekIndex == 0
        ? DateTime.sunday
        : localizations.firstDayOfWeekIndex;
    final startOffset = (selectedDate.weekday - firstWeekday + 7) % 7;
    final weekStart = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day - startOffset,
    );

    final selectedOffset = (selectedDate.weekday - firstWeekday + 7) % 7;
    final targetDate = weekStart.add(Duration(days: (selectedOffset + 1) % 7));
    await tester.tap(find.byKey(ValueKey('tasks-day-${_dateKey(targetDate)}')));
    await tester.pump();
    expect(
      find.text(formatTaskDateLabel(targetDate, localizations)),
      findsOneWidget,
    );
    expect(find.text('Scheduled ${_dateKey(targetDate)}'), findsOneWidget);

    await tester.fling(selector, const Offset(-240, 0), 900);
    await tester.pumpAndSettle();
    final nextSelectedDate = targetDate.add(const Duration(days: 7));
    expect(
      find.byKey(ValueKey('tasks-day-${_dateKey(nextSelectedDate)}')),
      findsOneWidget,
    );
    expect(
      find.text(formatTaskDateLabel(nextSelectedDate, localizations)),
      findsOneWidget,
    );
    expect(
      find.text('Scheduled ${_dateKey(nextSelectedDate)}'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('open-task-calendar')));
    await tester.pumpAndSettle();
    final calendarScreen = tester.widget<TaskCalendarScreen>(
      find.byType(TaskCalendarScreen),
    );
    expect(calendarScreen.date, _dateKey(nextSelectedDate));
  });

  testWidgets('Primary destinations navigate and Goals groups Systems', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('nav-insights')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
    expect(find.byKey(const Key('insights-title')), findsOneWidget);
    expect(find.text('No insights yet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-goals')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
    expect(find.byKey(const Key('goals-title')), findsOneWidget);
    expect(find.text('No active goals yet'), findsOneWidget);
    expect(find.byKey(const Key('create-first-goal')), findsOneWidget);
    _expectStandardGoalCards(tester);

    await tester.tap(find.byTooltip('Goal actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View systems'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('goals-title'))).data,
      'Systems',
    );
    expect(find.byKey(const Key('systems-empty-state')), findsOneWidget);
    expect(
      find.text('System management will be available in a later slice.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tasks-title')), findsOneWidget);
    expect(find.text('No tasks for this date'), findsOneWidget);
  });

  testWidgets('Insights shows a quiet illustrated empty state', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844));

    await tester.tap(find.byKey(const ValueKey('nav-insights')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('insights-title')), findsOneWidget);
    expect(find.text('No insights yet'), findsOneWidget);
    expect(
      find.byKey(const Key('insights-empty-illustration')),
      findsOneWidget,
    );
    expect(
      find.text(
        "See the patterns behind your progress, understand what's influencing it, and discover what might need to change.",
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('insights-create-goal')), findsOneWidget);
    expect(
      find.byKey(const Key('insights-create-goal-header')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('insights-life-system-model')), findsNothing);
    expect(find.text('94% consistency'), findsNothing);
    expect(find.text('38h / 45h'), findsNothing);
    expect(find.text('Morning Deep Work'), findsNothing);
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Insights CTA opens goal creation', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await tester.tap(find.byKey(const ValueKey('nav-insights')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('insights-create-goal')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('goal-outcome-field')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.byKey(const Key('goal-outcome-field')),
      'Build a calmer evening routine',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const Key('save-goal')));
    await tester.tap(find.byKey(const Key('save-goal')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.byKey(const Key('goals-title')), findsOneWidget);
    expect(find.text('Build a calmer evening routine'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-insights')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('insights-create-goal-header')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('goal-outcome-field')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Legacy Insights section query keeps the discovery overview', (
    tester,
  ) async {
    await _pumpApp(tester);

    final router = GoRouter.of(
      tester.element(find.byKey(const Key('home-greeting'))),
    );
    router.go('/insights?section=unknown');
    await tester.pumpAndSettle();

    expect(find.text('No insights yet'), findsOneWidget);
  });

  testWidgets('Insights empty state fits compact and expanded layouts', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(320, 800));
    await tester.tap(find.byKey(const ValueKey('nav-insights')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const Key('insights-empty-illustration')),
      findsOneWidget,
    );
    expect(
      tester
          .getRect(find.byKey(const Key('insights-empty-illustration')))
          .right,
      lessThanOrEqualTo(320),
    );

    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);
    expect(
      find.byKey(const Key('insights-empty-illustration')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tasks starts empty and can capture and complete a task', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tasks-empty-state')), findsOneWidget);
    expect(find.text('No tasks for this date'), findsOneWidget);
    expect(find.text('Plan weekly meals'), findsNothing);

    await tester.tap(find.text('Create a task'));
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
        of: find.byKey(const ValueKey('overview-flexible')),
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
    expect(find.text('Completed: Plan weekly meals'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Completed: Plan weekly meals'), findsNothing);
    expect(find.text('Plan weekly meals'), findsOneWidget);

    await tester.ensureVisible(find.byType(Checkbox).first);
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.text('Completed: Plan weekly meals'), findsOneWidget);

    await tester.tap(find.byKey(const Key('task-view-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Plan weekly meals'), findsOneWidget);
  });

  testWidgets('Task search distinguishes no matches and can be cleared', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      initialTasks: const [
        TaskItem(id: 'meal-plan', title: 'Plan weekly meals'),
      ],
    );

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('task-search')), 'dentist');
    await tester.pumpAndSettle();

    expect(find.text('No tasks match "dentist"'), findsOneWidget);
    expect(find.text('No tasks for this date'), findsNothing);
    expect(find.byKey(const Key('clear-task-search-field')), findsOneWidget);
    expect(find.byKey(const Key('clear-task-search-empty')), findsOneWidget);

    await tester.tap(find.byKey(const Key('clear-task-search-empty')));
    await tester.pumpAndSettle();
    expect(find.text('Plan weekly meals'), findsOneWidget);
    expect(find.byKey(const Key('clear-task-search-field')), findsNothing);
  });

  testWidgets('Completing a Home task can be undone', (tester) async {
    await _pumpApp(
      tester,
      initialTasks: const [TaskItem(id: 'water-plants', title: 'Water plants')],
    );

    await tester.tap(
      find.byKey(const ValueKey('home-task-checkbox-water-plants')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Completed: Water plants'), findsOneWidget);
    expect(find.text('Water plants'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('overview-completed')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Completed: Water plants'), findsNothing);
    expect(find.text('Water plants'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('overview-completed')),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Home completion count and link are scoped to Today', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    await _pumpApp(
      tester,
      initialTasks: [
        TaskItem(
          id: 'completed-today',
          title: 'Finished today',
          isCompleted: true,
          completedAt: now,
        ),
        TaskItem(
          id: 'completed-yesterday',
          title: 'Finished yesterday',
          isCompleted: true,
          completedAt: yesterday.add(const Duration(hours: 16)),
        ),
      ],
    );

    expect(
      find.descendant(
        of: find.byKey(const ValueKey('overview-completed')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('overview-completed')));
    await tester.pumpAndSettle();
    expect(find.text('Finished today'), findsOneWidget);
    expect(find.text('Finished yesterday'), findsNothing);
    expect(find.byKey(const Key('show-all-completed-tasks')), findsOneWidget);

    await tester.tap(find.byKey(const Key('show-all-completed-tasks')));
    await tester.pumpAndSettle();
    expect(find.text('Finished today'), findsOneWidget);
    expect(find.text('Finished yesterday'), findsOneWidget);
  });

  test('Completion timestamps are recorded once and cleared on undo', () {
    final completedAt = DateTime(2026, 12, 16, 11);
    final task = const TaskItem(id: 'daily-task', title: 'Daily task');
    final completed = task.withCompletion(true, completedAt: completedAt);

    expect(completed.completedAt, completedAt);
    expect(
      completed
          .withCompletion(
            true,
            completedAt: completedAt.add(const Duration(minutes: 1)),
          )
          .completedAt,
      completedAt,
    );
    expect(completed.withCompletion(false).completedAt, isNull);
  });

  testWidgets('Home previews upcoming tasks and events in date order', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime at(int daysFromToday, int hour) =>
        DateTime(today.year, today.month, today.day + daysFromToday, hour);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final nextDay = DateTime(today.year, today.month, today.day + 2);

    await _pumpApp(
      tester,
      size: const Size(390, 1200),
      initialTasks: [
        TaskItem(
          id: 'upcoming-task',
          title: 'Prepare notes',
          scheduledAt: at(1, 9),
        ),
        TaskItem(
          id: 'upcoming-task-fourth',
          title: 'Review outline',
          scheduledAt: at(2, 14),
        ),
        TaskItem(
          id: 'outside-window-task',
          title: 'Next month task',
          scheduledAt: at(8, 10),
        ),
        TaskItem(
          id: 'completed-future-task',
          title: 'Completed future task',
          scheduledAt: at(1, 8),
          isCompleted: true,
          completedAt: now,
        ),
      ],
      initialEvents: [
        CalendarEvent(
          id: 'upcoming-event',
          title: 'Planning session',
          startAt: at(1, 10),
          endAt: at(1, 11),
        ),
        CalendarEvent(
          id: 'all-day-event',
          title: 'Family day',
          startAt: nextDay,
          endAt: nextDay.add(const Duration(days: 1)),
          isAllDay: true,
        ),
        CalendarEvent(
          id: 'upcoming-event-fourth',
          title: 'Team check-in',
          startAt: at(3, 9),
          endAt: at(3, 10),
        ),
      ],
    );

    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Prepare notes'), findsOneWidget);
    expect(find.text('Planning session'), findsOneWidget);
    expect(find.text('Family day'), findsOneWidget);
    expect(find.textContaining('All day'), findsOneWidget);
    expect(find.text('Review outline'), findsNothing);
    expect(find.text('Team check-in'), findsNothing);
    expect(find.text('Next month task'), findsNothing);
    expect(find.text('Completed future task'), findsNothing);

    final upcomingEvent = find.byKey(
      const ValueKey('upcoming-event-upcoming-event'),
    );
    await tester.tap(upcomingEvent);
    await tester.pumpAndSettle();
    final calendarScreen = tester.widget<TaskCalendarScreen>(
      find.byType(TaskCalendarScreen),
    );
    expect(calendarScreen.date, _dateKey(tomorrow));
    expect(
      tester.widget<SfCalendar>(find.byType(SfCalendar)).view,
      CalendarView.week,
    );
  });

  testWidgets('Tasks date label uses a short weekday and month', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('overview-scheduled')));
    await tester.pumpAndSettle();

    final localizations = MaterialLocalizations.of(
      tester.element(find.byKey(const Key('tasks-week-days'))),
    );
    expect(
      find.text(formatTaskDateLabel(DateTime.now(), localizations)),
      findsOneWidget,
    );
  });

  testWidgets('Calendar creates tasks and events in Syncfusion views', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('task-syncfusion-calendar')), findsNothing);
    expect(find.byKey(const Key('task-search')), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.text('Create a task'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-task-calendar')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('task-calendar-title')), findsOneWidget);
    expect(find.byType(SfCalendar), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);
    expect(
      Theme.of(tester.element(find.byTooltip('Back to tasks')))
          .appBarTheme
          .titleTextStyle,
      AppTypography.pageTitle,
    );
    _expectFlatHeaderAction(tester, find.byTooltip('Back to tasks'));
    expect(find.byTooltip('Go to today'), findsNothing);
    expect(find.byKey(const Key('calendar-date-period')), findsOneWidget);
    expect(find.byKey(const Key('calendar-filter-pill')), findsOneWidget);
    expect(find.byKey(const Key('calendar-view-pill')), findsOneWidget);

    final calendar = tester.widget<SfCalendar>(find.byType(SfCalendar));
    expect(calendar.view, CalendarView.week);
    expect(calendar.appointmentBuilder, isNotNull);
    expect(calendar.headerHeight, 0);
    expect(calendar.showDatePickerButton, isFalse);
    expect(calendar.showNavigationArrow, isFalse);
    expect(calendar.viewHeaderHeight, 56);
    expect(find.byTooltip('Filter: All'), findsOneWidget);
    expect(find.byKey(const Key('calendar-view-all')), findsNothing);
    expect(calendar.monthViewSettings.showAgenda, isTrue);
    expect(calendar.monthViewSettings.appointmentDisplayCount, 3);
    expect(
      calendar.monthViewSettings.appointmentDisplayMode,
      MonthAppointmentDisplayMode.appointment,
    );

    final addButton = tester.widget<FloatingActionButton>(
      find.byKey(const Key('calendar-add')),
    );
    expect(addButton.backgroundColor, AppColors.primary);
    expect(addButton.foregroundColor, AppColors.surface);
    expect(addButton.shape, const CircleBorder());
    expect(
      tester.getSize(find.byKey(const Key('calendar-add'))),
      const Size(64, 64),
    );

    await tester.tap(find.byKey(const Key('calendar-date-period')));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('calendar-add')));
    await tester.pumpAndSettle();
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

    await tester.tap(find.byKey(const Key('calendar-add')));
    await tester.pumpAndSettle();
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
    final now = DateTime.now();
    final selectedDay = DateTime(now.year, now.month, now.day);
    final scheduledTask = TaskItem(
      id: 'scheduled-task',
      title: 'Prepare presentation',
      scheduledAt: selectedDay.add(const Duration(hours: 9)),
      durationMinutes: 45,
    );
    final calendarEvent = CalendarEvent(
      id: 'planning-session',
      title: 'Planning session',
      startAt: selectedDay.add(const Duration(hours: 9)),
      endAt: selectedDay.add(const Duration(hours: 10)),
      notes: 'Review the weekly plan.',
    );
    final secondEvent = CalendarEvent(
      id: 'dentist-appointment',
      title: 'Dentist appointment',
      startAt: selectedDay.add(const Duration(hours: 9)),
      endAt: selectedDay.add(const Duration(hours: 10)),
    );
    final thirdEvent = CalendarEvent(
      id: 'team-check-in',
      title: 'Team check-in',
      startAt: selectedDay.add(const Duration(hours: 9)),
      endAt: selectedDay.add(const Duration(hours: 10)),
    );

    await _pumpApp(
      tester,
      size: const Size(320, 760),
      initialEvents: [calendarEvent, secondEvent, thirdEvent],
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
    expect(tester.takeException(), isNull);

    final calendar = tester.widget<SfCalendar>(find.byType(SfCalendar));
    final dataSource = calendar.dataSource!;
    expect(dataSource.appointments, hasLength(4));
    final appointments = dataSource.appointments!.cast<Appointment>();
    final taskAppointment = appointments.singleWhere(
      (appointment) => appointment.id == 'task:scheduled-task',
    );
    final eventAppointment = appointments.singleWhere(
      (appointment) => appointment.id == 'event:planning-session',
    );
    expect(taskAppointment.subject, scheduledTask.title);
    expect(taskAppointment.startTime, scheduledTask.scheduledAt);
    expect(
      taskAppointment.endTime,
      selectedDay.add(const Duration(hours: 9, minutes: 45)),
    );
    expect(taskAppointment.isAllDay, isFalse);
    expect(eventAppointment.subject, calendarEvent.title);
    expect(eventAppointment.startTime, calendarEvent.startAt);
    expect(eventAppointment.endTime, calendarEvent.endAt);
    expect(eventAppointment.color, AppColors.secondary);
    expect(find.text('Prepare presentation'), findsWidgets);

    await tester.tap(find.byKey(const Key('calendar-filter-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tasks').last);
    await tester.pumpAndSettle();
    var filteredAppointments = tester
        .widget<SfCalendar>(find.byType(SfCalendar))
        .dataSource!
        .appointments!
        .cast<Appointment>();
    expect(filteredAppointments, hasLength(1));
    expect(filteredAppointments.single.id, 'task:scheduled-task');

    await tester.tap(find.byKey(const Key('calendar-filter-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Events').last);
    await tester.pumpAndSettle();
    filteredAppointments = tester
        .widget<SfCalendar>(find.byType(SfCalendar))
        .dataSource!
        .appointments!
        .cast<Appointment>();
    expect(filteredAppointments, hasLength(3));
    expect(
      filteredAppointments.every(
        (item) => item.id.toString().startsWith('event:'),
      ),
      isTrue,
    );

    await tester.tap(find.byKey(const Key('calendar-filter-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar-view-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Month').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<SfCalendar>(find.byType(SfCalendar)).view,
      CalendarView.month,
    );
    expect(find.textContaining('more'), findsWidgets);

    await tester.tap(find.byKey(const Key('calendar-view-menu')));
    await tester.pumpAndSettle();
    expect(find.text('More views'), findsOneWidget);
    for (final viewLabel in [
      'Month',
      'Week',
      'Day',
      'Schedule',
      'Work week',
      'Timeline week',
      'Timeline work week',
      'Timeline day',
      'Timeline month',
    ]) {
      expect(find.text(viewLabel).last, findsOneWidget);
    }
    await tester.tap(find.text('Work week'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SfCalendar>(find.byType(SfCalendar)).view,
      CalendarView.workWeek,
    );

    await tester.tap(find.byKey(const Key('calendar-view-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SfCalendar>(find.byType(SfCalendar)).view,
      CalendarView.schedule,
    );
  });

  testWidgets('Calendar task actions edit and complete scheduled tasks', (
    tester,
  ) async {
    final now = DateTime.now();
    final selectedDay = DateTime(now.year, now.month, now.day);
    await _pumpApp(
      tester,
      initialTasks: [
        TaskItem(
          id: 'calendar-task',
          title: 'Prepare presentation',
          scheduledAt: selectedDay.add(const Duration(hours: 9)),
          durationMinutes: 45,
        ),
      ],
    );

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-task-calendar')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<SfCalendar>(find.byType(SfCalendar))
          .dataSource!
          .appointments,
      hasLength(1),
    );
    await tester.tap(find.byKey(const Key('calendar-view-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schedule'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prepare presentation').first);
    await tester.pumpAndSettle();
    expect(find.text('Mark complete'), findsOneWidget);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit task'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('calendar-task-title')),
      'Prepare final presentation',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-calendar-task')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SfCalendar>(find.byType(SfCalendar))
          .dataSource!
          .appointments!
          .cast<Appointment>()
          .single
          .subject,
      'Prepare final presentation',
    );

    await tester.tap(find.text('Prepare final presentation').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark complete'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SfCalendar>(find.byType(SfCalendar))
          .dataSource!
          .appointments,
      isEmpty,
    );
    expect(find.text('Completed: Prepare final presentation'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SfCalendar>(find.byType(SfCalendar))
          .dataSource!
          .appointments,
      hasLength(1),
    );
  });

  testWidgets('Calendar controls fit an expanded window', (tester) async {
    await _pumpApp(tester, size: const Size(1024, 900));

    final router = GoRouter.of(
      tester.element(find.byKey(const Key('home-greeting'))),
    );
    router.go('/tasks/calendar');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byTooltip('Filter: All'), findsOneWidget);
    expect(tester.getRect(find.byType(SfCalendar)).width, greaterThan(700));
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
      expect(action.iconSize, isNull);
      expect(action.style, isNull);
      _expectFlatHeaderAction(tester, find.byTooltip(tooltip));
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
        authSessionProvider.overrideWith(
          (ref) => const AuthSession(email: 'tester@hitydes.local'),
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

void _expectFlatHeaderAction(WidgetTester tester, Finder action) {
  final buttonFinder = find
      .ancestor(of: action, matching: find.byType(IconButton))
      .first;
  final button = tester.widget<IconButton>(buttonFinder);
  final style = Theme.of(tester.element(buttonFinder)).iconButtonTheme.style!;

  expect(button.style, isNull);
  expect(style.backgroundColor?.resolve({}), Colors.transparent);
  expect(style.iconSize?.resolve({}), 24);
  expect(style.minimumSize?.resolve({}), const Size.square(48));
  expect(
    style.shape?.resolve({}),
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.control),
    ),
  );
  expect(tester.getSize(buttonFinder), const Size.square(48));
}

void _expectHeaderOutsideScrollable(Finder header) {
  expect(
    find.ancestor(of: header, matching: find.byType(Scrollable)),
    findsNothing,
  );
}

void _expectStandardGoalCards(WidgetTester tester) {
  final expectedShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadii.surface),
    side: const BorderSide(color: AppColors.border),
  );
  final cards = tester.widgetList<Card>(find.byType(Card));
  expect(cards, isNotEmpty);
  for (final card in cards) {
    expect(card.shape, expectedShape);
  }
}

String _dateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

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
