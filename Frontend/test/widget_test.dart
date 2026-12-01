import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitydes/app.dart';
import 'package:hitydes/core/theme/app_tokens.dart';
import 'package:hitydes/features/home/presentation/selected_home_date_provider.dart';

void main() {
  testWidgets('Home starts empty and exposes four destinations', (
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
    expect(find.byKey(const Key('home-profile-image')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('home-profile-image'))),
      const Size(40, 40),
    );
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
    expect(
      find.text('There are no observations to review yet.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('nav-goals')));
    await tester.pumpAndSettle();
    expect(find.text('Goals and systems'), findsOneWidget);
    expect(
      find.text('Your goals and systems will appear here when you add them.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Systems'));
    await tester.pumpAndSettle();
    expect(
      find.text('System management will be available in a later slice.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('nav-tasks')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Task capture and planning will be available in a later slice.',
      ),
      findsOneWidget,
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
    final profileButton = find
        .ancestor(
          of: find.byTooltip('Profile'),
          matching: find.byType(IconButton),
        )
        .first;
    final needsInputRect = tester.getRect(needsInputButton);
    final notificationsRect = tester.getRect(notificationsButton);
    final profileRect = tester.getRect(profileButton);
    expect(notificationsRect.left - needsInputRect.right, AppSpacing.xs);
    expect(profileRect.left - notificationsRect.right, AppSpacing.xs);

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('You have no notifications.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Needs your input'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing needs your input right now.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(
      find.text('Profile settings will be available in a later slice.'),
      findsOneWidget,
    );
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
      tester.getRect(find.byTooltip('Profile')).right,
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
}

Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  DateTime? initialDate,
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
