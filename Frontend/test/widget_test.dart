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
import 'package:hitydes/features/home/presentation/selected_home_date_provider.dart';
import 'package:hitydes/features/tasks/presentation/task_calendar_events.dart';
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
    await _pumpApp(tester, initialDate: DateTime(2026, 11, 27));

    expect(find.text('Hitydes'), findsOneWidget);
    final localizations = MaterialLocalizations.of(
      tester.element(find.byKey(const Key('home-week-days'))),
    );
    expect(find.byKey(const Key('home-week-days')), findsOneWidget);
    expect(find.byKey(const ValueKey('home-day-2026-11-27')), findsOneWidget);
    expect(
      find.text(
        'Activities for ${formatTaskDateLabel(DateTime(2026, 11, 27), localizations)}',
      ),
      findsOneWidget,
    );
    expect(find.text('Today'), findsNothing);
    expect(find.textContaining('Week of'), findsNothing);
    expect(find.byKey(const Key('open-date-picker')), findsNothing);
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

  testWidgets('Destination titles and header actions share app styles', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(
      tester.widget<Text>(find.text('Hitydes')).style,
      AppTypography.brand.copyWith(color: AppColors.textPrimary),
    );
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
      find.text(
        'Activities for ${formatTaskDateLabel(weekStart, localizations)}',
      ),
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
        'Activities for ${formatTaskDateLabel(nextWeekStart, localizations)}',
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
    expect(find.byKey(const Key('insights-title')), findsOneWidget);
    expect(find.text('No discoveries yet'), findsOneWidget);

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
    _expectStandardGoalCards(tester);
    expect(
      find.text('System management will be available in a later slice.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tasks-title')), findsOneWidget);
    expect(find.text('No tasks for this date'), findsOneWidget);
  });

  testWidgets('Insights maps current data sources to discoveries', (
    tester,
  ) async {
    await _pumpApp(tester, size: const Size(390, 844));

    await tester.tap(find.byKey(const ValueKey('nav-insights')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('insights-title')), findsOneWidget);
    expect(find.text('No discoveries yet'), findsOneWidget);
    for (final entry in const {
      'goals': 'Goals',
      'systems': 'Systems',
      'tasks': 'Tasks',
    }.entries) {
      expect(
        find.descendant(
          of: find.byKey(ValueKey('insights-source-${entry.key}')),
          matching: find.text(entry.value),
        ),
        findsOneWidget,
      );
    }
    expect(find.text('Patterns appear as evidence builds.'), findsNothing);
    expect(find.text('Active goals'), findsNothing);
    expect(find.text('Open tasks'), findsNothing);
    expect(find.text('Overview'), findsNothing);
    expect(find.text('Patterns'), findsNothing);
    expect(
      find.text(
        'Explore the systems, rhythms, and conditions shaping your life.',
      ),
      findsNothing,
    );
    expect(find.text('No patterns to review yet'), findsNothing);
    expect(find.text('92% Confidence'), findsNothing);
    expect(find.text('94% consistency'), findsNothing);
    expect(find.text('38h / 45h'), findsNothing);
    expect(find.text('Morning Deep Work'), findsNothing);
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Insights system metric opens Goals Systems', (tester) async {
    await _pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('nav-insights')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('insights-source-systems')));
    await tester.pumpAndSettle();
    expect(
      find.text('System management will be available in a later slice.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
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

    expect(find.text('No discoveries yet'), findsOneWidget);
  });

  testWidgets('Insights data nodes link to Goals and Tasks', (tester) async {
    await _pumpApp(tester, size: const Size(390, 844));
    await tester.tap(find.byKey(const ValueKey('nav-insights')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('insights-source-goals')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('goals-title')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-insights')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('insights-source-tasks')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tasks-title')), findsOneWidget);
  });

  testWidgets('Insights fits compact and expanded layouts', (tester) async {
    await _pumpApp(tester, size: const Size(320, 800));
    await tester.tap(find.byKey(const ValueKey('nav-insights')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsNothing);
    expect(find.byKey(const ValueKey('insights-source-goals')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('insights-source-systems')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('insights-source-tasks')), findsOneWidget);
    expect(tester.takeException(), isNull);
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

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Completed: Water plants'), findsNothing);
    expect(find.text('Water plants'), findsOneWidget);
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
    expect(
      Theme.of(
        tester.element(find.byTooltip('Back to tasks')),
      ).appBarTheme.titleTextStyle,
      AppTypography.pageTitle,
    );
    _expectFlatHeaderAction(tester, find.byTooltip('Back to tasks'));
    _expectFlatHeaderAction(tester, find.byTooltip('Go to today'));

    final calendar = tester.widget<SfCalendar>(find.byType(SfCalendar));
    expect(calendar.view, CalendarView.month);
    expect(calendar.appointmentBuilder, isNotNull);
    expect(calendar.monthViewSettings.showAgenda, isTrue);
    expect(calendar.monthViewSettings.appointmentDisplayCount, 3);
    expect(
      calendar.monthViewSettings.appointmentDisplayMode,
      MonthAppointmentDisplayMode.appointment,
    );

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
      initialDate: selectedDay,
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
    expect(find.textContaining('3 events'), findsOneWidget);
    expect(find.textContaining('1 task'), findsOneWidget);
    expect(find.textContaining('more'), findsWidgets);
    expect(find.text('Prepare presentation'), findsWidgets);

    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    var filteredAppointments = tester
        .widget<SfCalendar>(find.byType(SfCalendar))
        .dataSource!
        .appointments!
        .cast<Appointment>();
    expect(filteredAppointments, hasLength(1));
    expect(filteredAppointments.single.id, 'task:scheduled-task');

    await tester.tap(find.text('Events'));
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

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar-view-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Week').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<SfCalendar>(find.byType(SfCalendar)).view,
      CalendarView.week,
    );

    await tester.tap(find.byKey(const Key('calendar-view-all')));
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
      initialDate: selectedDay,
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
    await tester.tap(find.byKey(const Key('calendar-view-all')));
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
    expect(find.textContaining('1 task'), findsOneWidget);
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
    expect(find.textContaining('0 tasks'), findsOneWidget);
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
