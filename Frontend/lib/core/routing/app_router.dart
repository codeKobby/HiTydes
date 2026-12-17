import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_state.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/auth_entry_screens.dart';
import '../../features/auth/presentation/email_code_screen.dart';
import '../../features/auth/presentation/password_recovery_screens.dart';
import '../../features/onboarding/presentation/onboarding_preview_screen.dart';
import '../../features/onboarding/presentation/onboarding_goal_screens.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/onboarding_welcome_screen.dart';
import '../widgets/app_empty_state_illustration.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/goals/presentation/goals_screen.dart';
import '../../features/insights/presentation/insights_screen.dart';
import '../../features/placeholders/presentation/placeholder_screens.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/tasks/presentation/task_calendar_screen.dart';
import '../../features/tasks/presentation/tasks_screen.dart';
import '../navigation/app_shell.dart';

final _authRouterRefreshProvider = Provider<_AuthRouterRefresh>((ref) {
  final refresh = _AuthRouterRefresh();
  ref.listen(authSessionProvider, (_, _) => refresh.refresh());
  ref.listen(verifiedRecoveryEmailProvider, (_, _) => refresh.refresh());
  ref.onDispose(refresh.dispose);
  return refresh;
});

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ref.watch(_authRouterRefreshProvider);
  final router = GoRouter(
    initialLocation: '/welcome',
    refreshListenable: refresh,
    redirect: (context, state) {
      final path = state.matchedLocation;
      final isAuthenticated = ref.read(authSessionProvider) != null;
      final isWelcome = path == '/welcome';
      final isOnboarding = path.startsWith('/onboarding');
      final isAuth = path.startsWith('/auth/');
      final isPublic = isWelcome || isOnboarding || isAuth;

      if (path == '/auth/reset-password' &&
          ref.read(verifiedRecoveryEmailProvider) == null) {
        return '/auth/forgot-password';
      }
      if ((path == '/auth/confirm-email' || path == '/auth/recovery-code') &&
          (state.uri.queryParameters['email'] ?? '').isEmpty) {
        return path == '/auth/confirm-email'
            ? '/auth/sign-up'
            : '/auth/forgot-password';
      }
      if (!isAuthenticated && !isPublic) return '/welcome';
      if (isAuthenticated && isPublic) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'entry',
        redirect: (context, state) => '/welcome',
      ),
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) => const OnboardingWelcomeScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => OnboardingScreen(
          initialStep:
              int.tryParse(state.uri.queryParameters['step'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/onboarding/goal-intro',
        name: 'onboarding-goal-intro',
        builder: (context, state) => const OnboardingGoalIntroScreen(),
      ),
      GoRoute(
        path: '/onboarding/goal',
        name: 'onboarding-goal',
        builder: (context, state) => const OnboardingGoalSetupScreen(),
      ),
      GoRoute(
        path: '/onboarding/preview',
        name: 'onboarding-preview',
        builder: (context, state) => const OnboardingPreviewScreen(),
      ),
      GoRoute(
        path: '/auth/sign-in',
        name: 'sign-in',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/auth/sign-up',
        name: 'sign-up',
        builder: (context, state) => SignUpScreen(
          initialEmail: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      GoRoute(
        path: '/auth/confirm-email',
        name: 'confirm-email',
        builder: (context, state) => EmailCodeScreen(
          email: state.uri.queryParameters['email'] ?? '',
          purpose: AuthCodePurpose.emailConfirmation,
        ),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => ForgotPasswordScreen(
          initialEmail: state.uri.queryParameters['email'] ?? '',
        ),
      ),
      GoRoute(
        path: '/auth/recovery-code',
        name: 'recovery-code',
        builder: (context, state) => EmailCodeScreen(
          email: state.uri.queryParameters['email'] ?? '',
          purpose: AuthCodePurpose.passwordRecovery,
        ),
      ),
      GoRoute(
        path: '/auth/reset-password',
        name: 'reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tasks',
                name: 'tasks',
                builder: (context, state) => TasksScreen(
                  filter: state.uri.queryParameters['filter'],
                  date: state.uri.queryParameters['date'],
                  completedOn: state.uri.queryParameters['completedOn'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/insights',
                name: 'insights',
                builder: (context, state) => const InsightsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/goals',
                name: 'goals',
                builder: (context, state) => GoalsScreen(
                  section: GoalsSection.fromValue(
                    state.uri.queryParameters['section'],
                  ),
                ),
              ),
              GoRoute(
                path: '/goals/create',
                name: 'goal-create',
                builder: (context, state) => const GoalsScreen(
                  section: GoalsSection.goals,
                  openCreateEditor: true,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                name: 'settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/tasks/calendar',
        name: 'tasks-calendar',
        builder: (context, state) =>
            TaskCalendarScreen(date: state.uri.queryParameters['date']),
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const UtilityPlaceholderScreen(
          title: 'Notifications',
          message: 'You have no notifications.',
          illustrationKind: AppEmptyStateIllustrationKind.notifications,
        ),
      ),
      GoRoute(
        path: '/needs-input',
        name: 'needs-input',
        builder: (context, state) => const UtilityPlaceholderScreen(
          title: 'Needs your input',
          message: 'Nothing needs your input right now.',
          illustrationKind: AppEmptyStateIllustrationKind.inbox,
        ),
      ),
      GoRoute(
        path: '/settings/profile',
        name: 'settings-profile',
        builder: (context, state) => const UtilityPlaceholderScreen(
          title: 'Profile',
          message: 'Profile details will be available in a later slice.',
          illustrationKind: AppEmptyStateIllustrationKind.profile,
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});

class _AuthRouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}
