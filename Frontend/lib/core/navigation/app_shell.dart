import 'package:material_ui/material_ui.dart';
import 'package:hitydes/core/icons/app_icon.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_tokens.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const destinations = <_Destination>[
    _Destination(
      label: 'Home',
      icon: AppIcons.home,
      selectedIcon: AppIcons.homeSelected,
    ),
    _Destination(
      label: 'Tasks',
      icon: AppIcons.taskList,
      selectedIcon: AppIcons.taskListSelected,
    ),
    _Destination(
      label: 'Insights',
      icon: AppIcons.insights,
      selectedIcon: AppIcons.insightsSelected,
    ),
    _Destination(
      label: 'Goals',
      icon: AppIcons.flag,
      selectedIcon: AppIcons.flagSelected,
    ),
    _Destination(
      label: 'Settings',
      icon: AppIcons.settings,
      selectedIcon: AppIcons.settingsSelected,
    ),
  ];

  void _selectDestination(int index) {
    if (index < 0 || index >= navigationShell.route.branches.length) return;

    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleDestinations = AppShell.destinations
        .take(navigationShell.route.branches.length)
        .toList(growable: false);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= AppBreakpoints.expandedNavigation) {
          return Scaffold(
            body: SafeArea(
              child: Row(
                children: [
                  _Sidebar(
                    destinations: visibleDestinations,
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: _selectDestination,
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: navigationShell),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(child: navigationShell),
          bottomNavigationBar: _BottomNavigation(
            destinations: visibleDestinations,
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _selectDestination,
          ),
        );
      },
    );
  }
}

class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const Key('app-bottom-navigation'),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(
            children: [
              for (var index = 0; index < destinations.length; index++)
                Expanded(
                  child: _BottomNavigationItem(
                    key: ValueKey(
                      'nav-${destinations[index].label.toLowerCase()}',
                    ),
                    destination: destinations[index],
                    selected: selectedIndex == index,
                    onTap: () => onDestinationSelected(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavigationItem extends StatelessWidget {
  const _BottomNavigationItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foregroundColor = selected
        ? AppColors.primary
        : AppColors.textSecondary;

    return Semantics(
      label: destination.label,
      button: true,
      selected: selected,
      child: Tooltip(
        message: destination.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadii.input),
            child: SizedBox(
              key: ValueKey('nav-target-${destination.label.toLowerCase()}'),
              height: 76,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: Center(
                        child: AnimatedContainer(
                          key: selected
                              ? const Key('nav-active-indicator')
                              : null,
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOut,
                          width: selected ? 32 : 0,
                          height: 4,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(
                              AppRadii.feature,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 44,
                        height: 32,
                        child: AppIcon(
                          selected
                              ? destination.selectedIcon
                              : destination.icon,
                          size: 24,
                          color: foregroundColor,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        destination.label,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: foregroundColor,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xxl,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Text(
              'Hitydes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 26,
                letterSpacing: -0.6,
              ),
            ),
          ),
          Expanded(
            child: NavigationRail(
              key: const Key('app-navigation-rail'),
              extended: true,
              minExtendedWidth: 240,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(
                    icon: AppIcon(destination.icon),
                    selectedIcon: AppIcon(destination.selectedIcon),
                    label: Text(destination.label),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Destination {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String icon;
  final String selectedIcon;
}
