import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hitydes/app.dart';
import 'package:hitydes/core/routing/app_router.dart';
import 'package:hitydes/core/theme/app_tokens.dart';
import 'package:hitydes/core/theme/app_theme.dart';
import 'package:hitydes/features/auth/auth_state.dart';
import 'package:hitydes/features/auth/presentation/auth_entry_screens.dart';
import 'package:hitydes/features/goals/presentation/goals_controller.dart';
import 'package:hitydes/features/onboarding/domain/onboarding_draft.dart';

void main() {
  testWidgets('sign-up form fits a compact mobile viewport', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: AppTheme.light, home: const SignUpScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final authHeader = find.byKey(const Key('auth-page-header'));
    expect(authHeader, findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.byType(EditableText), findsNWidgets(2));

    final headerTop = tester.getTopLeft(authHeader).dy;
    final scrollable = find
        .descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.drag(scrollable, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(
      tester.state<ScrollableState>(scrollable).position.pixels,
      greaterThan(0),
    );
    expect(tester.getTopLeft(authHeader).dy, headerTop);
    expect(tester.takeException(), isNull);
  });

  testWidgets('welcome intro leads into onboarding with sign-in hierarchy', (
    tester,
  ) async {
    await _pumpFreshApp(tester);

    expect(
      find.text(
        'Build systems that turn your goals into lasting progress, adapting as life changes.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('welcome-illustration')), findsOneWidget);
    expect(find.byKey(const Key('welcome-continue')), findsOneWidget);
    expect(find.text('Already have an account?'), findsOneWidget);
    expect(find.byKey(const Key('welcome-sign-in')), findsOneWidget);

    final accountPrompt = tester.widget<Text>(
      find.text('Already have an account?'),
    );
    expect(accountPrompt.style?.color, AppColors.textSecondary);

    await tester.tap(find.byKey(const Key('welcome-continue')));
    await tester.pumpAndSettle();

    expect(find.text('When were you born?'), findsOneWidget);
    expect(find.text('Step 1 of 7'), findsOneWidget);
    expect(find.text('Already have an account?'), findsNothing);
    expect(find.byKey(const Key('onboarding-skip')), findsNothing);
    expect(
      find.text(
        'Your date of birth can help tailor guidance to your life stage. This is optional.',
      ),
      findsOneWidget,
    );
    final progress = tester.widget<LinearProgressIndicator>(
      find.byKey(const Key('onboarding-progress')),
    );
    expect(progress.value, closeTo(1 / 7, 0.001));
    expect(progress.minHeight, 8);
    expect(tester.takeException(), isNull);
  });

  testWidgets('welcome screen fits a compact mobile viewport', (tester) async {
    await _pumpFreshApp(tester, size: const Size(320, 640));

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('welcome-continue')), findsOneWidget);
    expect(find.byKey(const Key('welcome-sign-in')), findsOneWidget);

    await tester.tap(find.byKey(const Key('welcome-continue')));
    await tester.pumpAndSettle();
    expect(find.text('When were you born?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('birth date picker opens on the year view with app styling', (
    tester,
  ) async {
    await _pumpFreshApp(tester);
    await tester.tap(find.byKey(const Key('welcome-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding-date-of-birth')));
    await tester.pumpAndSettle();

    final pickerFinder = find.byType(DatePickerDialog);
    expect(pickerFinder, findsOneWidget);
    final picker = tester.widget<DatePickerDialog>(pickerFinder);
    expect(picker.initialCalendarMode, DatePickerMode.year);
    expect(
      Theme.of(tester.element(pickerFinder))
          .datePickerTheme
          .headerBackgroundColor,
      AppColors.primarySubtle,
    );
    expect(find.text('Use date'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selection tiles stay in place and Other opens a description', (
    tester,
  ) async {
    final container = await _pumpFreshApp(tester);
    await tester.tap(find.byKey(const Key('welcome-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding-continue')));
    await tester.pumpAndSettle();

    final employedTile = find.byKey(
      const Key('onboarding-situations-option-0'),
    );
    final before = tester.getRect(employedTile);
    await tester.tap(employedTile);
    await tester.pumpAndSettle();
    expect(tester.getRect(employedTile), before);

    await tester.tap(find.byKey(const Key('onboarding-situations-option-5')));
    await tester.pumpAndSettle();
    final situationField = find.byKey(const Key('onboarding-other-situation'));
    expect(situationField, findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding-continue')));
    await tester.pumpAndSettle();
    expect(
      find.text('Add a description, or remove “Other” to continue.'),
      findsOneWidget,
    );

    await tester.enterText(situationField, 'Taking time between jobs');
    await tester.tap(find.byKey(const Key('onboarding-continue')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('onboarding-responsibilities-option-5')),
    );
    await tester.pumpAndSettle();
    final responsibilityField = find.byKey(
      const Key('onboarding-other-responsibility'),
    );
    expect(responsibilityField, findsOneWidget);
    await tester.enterText(responsibilityField, 'Volunteering');
    expect(
      container.read(onboardingDraftProvider).otherResponsibility,
      'Volunteering',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('first goal setup can be deferred', (tester) async {
    final container = await _pumpFreshApp(tester);
    await tester.tap(find.byKey(const Key('welcome-continue')));
    await tester.pumpAndSettle();

    for (var step = 0; step < 4; step++) {
      await tester.tap(find.byKey(const Key('onboarding-continue')));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byKey(const Key('onboarding-goal-defer')));
    await tester.pumpAndSettle();

    expect(
      find.text('A better approach starts with your real life.'),
      findsOneWidget,
    );
    expect(find.text('Your first goal'), findsNothing);
    expect(
      find.byKey(const Key('onboarding-add-goal-from-preview')),
      findsOneWidget,
    );
    expect(container.read(onboardingDraftProvider).firstGoal, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('root entry opens welcome', (tester) async {
    final container = await _pumpFreshApp(tester);

    container.read(appRouterProvider).go('/');
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Build systems that turn your goals into lasting progress, adapting as life changes.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('welcome-continue')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guided onboarding opens preview and account verifies by code', (
    tester,
  ) async {
    final container = await _pumpFreshApp(tester);
    await tester.tap(find.byKey(const Key('welcome-continue')));
    await tester.pumpAndSettle();
    container
        .read(onboardingDraftProvider.notifier)
        .toggleResponsibility('Work');
    container.read(onboardingDraftProvider.notifier).toggleInterest('Health');
    await tester.pumpAndSettle();

    for (var step = 0; step < 4; step++) {
      await tester.tap(find.byKey(const Key('onboarding-continue')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Let’s start with a goal.'), findsOneWidget);
    expect(find.text('Step 5 of 7'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding-goal-start')));
    await tester.pumpAndSettle();
    expect(find.text('What would you like to work toward?'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('onboarding-goal-outcome')),
      'Make more time for reading',
    );
    await tester.enterText(
      find.byKey(const Key('onboarding-goal-reason')),
      'I want to keep learning',
    );
    await tester.tap(find.byKey(const Key('onboarding-goal-save')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.text('A better approach starts with your real life.'),
      findsOneWidget,
    );
    expect(find.text('Step 7 of 7'), findsOneWidget);
    expect(find.text('Already have an account?'), findsNothing);
    expect(find.byKey(const Key('onboarding-skip')), findsNothing);
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byKey(const Key('onboarding-progress')),
          )
          .value,
      1,
    );
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Make more time for reading'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding-create-account')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.byKey(const Key('auth-apple')), findsOneWidget);
    expect(find.byKey(const Key('auth-google')), findsOneWidget);
    expect(find.textContaining('Preview mode'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.byType(EditableText), findsNWidgets(2));

    await tester.enterText(
      find.byType(EditableText).at(0),
      'new.person@example.com',
    );
    await tester.enterText(find.byType(EditableText).at(1), 'strong-password');
    await tester.tap(find.byKey(const Key('signup-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Confirm your email'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, '123');
    await tester.tap(find.byKey(const Key('auth-code-verify')));
    await tester.pumpAndSettle();
    expect(find.text('Enter all 6 digits.'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, '123456');
    await tester.tap(find.byKey(const Key('auth-code-verify')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-greeting')), findsOneWidget);
    expect(
      container.read(authSessionProvider)?.email,
      'new.person@example.com',
    );
    expect(
      container.read(savedInitialContextProvider)?.responsibilities,
      contains('Work'),
    );
    expect(
      container.read(savedInitialContextProvider)?.interests,
      contains('Health'),
    );
    expect(container.read(goalsProvider), hasLength(1));
    expect(
      container.read(goalsProvider).single.outcome,
      'Make more time for reading',
    );
    expect(
      container.read(goalsProvider).single.reason,
      'I want to keep learning',
    );
    expect(container.read(onboardingDraftProvider).hasAnswers, isFalse);
  });

  testWidgets('returning sign-in does not attach a new onboarding draft', (
    tester,
  ) async {
    final container = await _pumpFreshApp(tester);
    container
        .read(onboardingDraftProvider.notifier)
        .toggleResponsibility('Family or care');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('welcome-sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.enterText(
      find.byType(EditableText).at(0),
      'returning@example.com',
    );
    await tester.enterText(find.byType(EditableText).at(1), 'password');
    await tester.tap(find.byKey(const Key('signin-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-greeting')), findsOneWidget);
    expect(container.read(savedInitialContextProvider), isNull);
    expect(container.read(goalsProvider), isEmpty);
    expect(container.read(onboardingDraftProvider).hasAnswers, isFalse);
  });

  testWidgets(
    'social sign-in is offered and does not attach onboarding context',
    (tester) async {
      final container = await _pumpFreshApp(tester);
      container.read(onboardingDraftProvider.notifier).toggleInterest('Health');
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('welcome-sign-in')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('auth-apple')), findsOneWidget);
      expect(find.byKey(const Key('auth-google')), findsOneWidget);

      await tester.tap(find.byKey(const Key('auth-google')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home-greeting')), findsOneWidget);
      expect(
        container.read(authSessionProvider)?.email,
        'google.preview@hitydes.local',
      );
      expect(container.read(savedInitialContextProvider), isNull);
      expect(container.read(goalsProvider), isEmpty);
      expect(container.read(onboardingDraftProvider).hasAnswers, isFalse);
    },
  );

  testWidgets('password recovery verifies code before resetting password', (
    tester,
  ) async {
    await _pumpFreshApp(tester);
    await tester.tap(find.byKey(const Key('welcome-sign-in')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('forgot-password-link')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(EditableText).first,
      'returning@example.com',
    );
    await tester.tap(find.byKey(const Key('recovery-send-code')));
    await tester.pumpAndSettle();
    expect(find.text('Enter your code'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, '987654');
    await tester.tap(find.byKey(const Key('auth-code-verify')));
    await tester.pumpAndSettle();
    expect(find.text('Choose a new password'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).at(0), 'new-password-123');
    await tester.enterText(
      find.byType(EditableText).at(1),
      'different-password',
    );
    await tester.tap(find.byKey(const Key('reset-password-submit')));
    await tester.pumpAndSettle();
    expect(find.text('The passwords do not match.'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).at(1), 'new-password-123');
    await tester.tap(find.byKey(const Key('reset-password-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
}

Future<ProviderContainer> _pumpFreshApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const HitydesApp()),
  );
  await tester.pumpAndSettle();
  return container;
}
