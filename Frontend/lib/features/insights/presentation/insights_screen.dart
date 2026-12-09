import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import 'insights_controller.dart';
import 'insights_overview.dart';

enum InsightsSection {
  overview('Overview', 'overview'),
  systems('Systems', 'systems'),
  patterns('Patterns', 'patterns');

  const InsightsSection(this.label, this.value);

  final String label;
  final String value;

  static InsightsSection fromValue(String? value) => switch (value) {
    'systems' => InsightsSection.systems,
    'patterns' => InsightsSection.patterns,
    _ => InsightsSection.overview,
  };
}

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({this.section = InsightsSection.overview, super.key});

  final InsightsSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(insightsSummaryProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < AppBreakpoints.contentMaxWidth
            ? constraints.maxWidth
            : AppBreakpoints.contentMaxWidth;

        return Center(
          child: SizedBox(
            width: width,
            child: ListView(
              key: const PageStorageKey<String>('insights-scroll'),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              children: [
                Text(
                  'Insights',
                  key: const Key('insights-title'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                InsightsOverview(summary: summary),
              ],
            ),
          ),
        );
      },
    );
  }
}
