import 'package:go_router/go_router.dart';
import 'package:hitydes/core/icons/app_icon.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import 'insights_overview.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void createGoal() => context.go('/goals/create');

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < AppBreakpoints.contentMaxWidth
            ? constraints.maxWidth
            : AppBreakpoints.contentMaxWidth;

        return Center(
          child: SizedBox(
            width: width,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Insights',
                        key: const Key('insights-title'),
                        style: AppTypography.pageTitle,
                      ),
                      IconButton(
                        key: const Key('insights-create-goal-header'),
                        tooltip: 'Create a goal',
                        onPressed: createGoal,
                        icon: const AppIcon(AppIcons.add),
                      ),
                    ],
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Center(
                            child: InsightsOverview(onCreateGoal: createGoal),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
