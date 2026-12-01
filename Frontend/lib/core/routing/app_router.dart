import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/placeholders/presentation/placeholder_screens.dart';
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
                builder: (context, state) => TasksPlaceholderScreen(
                  filter: state.uri.queryParameters['filter'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/insights',
                name: 'insights',
                builder: (context, state) => const InsightsPlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/goals',
                name: 'goals',
                builder: (context, state) => GoalsPlaceholderScreen(
                  section: GoalsSection.fromValue(
                    state.uri.queryParameters['section'],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const UtilityPlaceholderScreen(
          title: 'Notifications',
          message: 'You have no notifications.',
          icon: Icons.notifications_none_outlined,
        ),
      ),
      GoRoute(
        path: '/needs-input',
        name: 'needs-input',
        builder: (context, state) => const UtilityPlaceholderScreen(
          title: 'Needs your input',
          message: 'Nothing needs your input right now.',
          icon: Icons.mark_email_read_outlined,
        ),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const UtilityPlaceholderScreen(
          title: 'Profile',
          message: 'Profile settings will be available in a later slice.',
          icon: Icons.person_outline,
        ),
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});
