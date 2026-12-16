import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../widgets/app_empty_state_illustration.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/goals/presentation/goals_screen.dart';
import '../../features/insights/presentation/insights_screen.dart';
import '../../features/placeholders/presentation/placeholder_screens.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/tasks/presentation/task_calendar_screen.dart';
import '../../features/tasks/presentation/tasks_screen.dart';
import '../navigation/app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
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
