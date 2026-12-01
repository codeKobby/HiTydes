import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hitydes/app.dart';
import 'package:hitydes/features/home/presentation/selected_home_date_provider.dart';

void main() {
  testWidgets('Home starts empty and exposes four destinations', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('Hitydes'), findsOneWidget);
    expect(find.text('Nothing planned yet'), findsOneWidget);
    expect(find.text("Today's activities"), findsOneWidget);
    expect(find.text('Daily overview'), findsOneWidget);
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
    expect(find.text('Needs your attention'), findsNothing);
    expect(find.text('Recent observations'), findsNothing);
    expect(find.byKey(const ValueKey('nav-home')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-tasks')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-insights')), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-goals')), findsOneWidget);
    expect(find.byKey(const Key('app-bottom-navigation')), findsOneWidget);
  });

  testWidgets('Selecting a day and moving weeks updates the workspace', (
    tester,
  ) async {
    await _pumpApp(tester, initialDate: DateTime(2026, 11, 27));

    await tester.tap(find.byKey(const ValueKey('home-day-2026-11-23')));
    await tester.pump();
    expect(
      find.text('Activities for Monday, November 23, 2026'),
      findsOneWidget,
    );

    expect(find.byTooltip('Previous week'), findsNothing);
    expect(find.byTooltip('Next week'), findsNothing);
    expect(find.byIcon(Icons.chevron_left), findsNothing);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    expect(find.byIcon(Icons.calendar_month_outlined), findsNothing);

    await tester.fling(
      find.byKey(const Key('home-week-days')),
      const Offset(-240, 0),
      900,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Activities for Monday, November 30, 2026'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('return-to-today')));
    await tester.pump();
    expect(find.text('Today'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-date-picker')));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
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

class _FixedSelectedHomeDateNotifier extends SelectedHomeDateNotifier {
  _FixedSelectedHomeDateNotifier(this.initialDate);

  final DateTime initialDate;

  @override
  DateTime build() =>
      DateTime(initialDate.year, initialDate.month, initialDate.day);
}
