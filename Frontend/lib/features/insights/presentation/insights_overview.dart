import 'package:material_ui/material_ui.dart';
import 'package:hitydes/core/icons/app_icon.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';

enum RhythmRange {
  day('Day'),
  week('Week'),
  month('Month'),
  quarter('Quarter'),
  year('Year'),
  custom('Custom');

  const RhythmRange(this.label);

  final String label;
}

class InsightsOverview extends StatelessWidget {
  const InsightsOverview({
    required this.selectedRange,
    required this.customRange,
    required this.onRangeSelected,
    super.key,
  });

  final RhythmRange selectedRange;
  final DateTimeRange? customRange;
  final ValueChanged<RhythmRange> onRangeSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ResponsivePair(
          first: const _LifeSystemsMap(),
          second: _PersonalRhythm(
            selectedRange: selectedRange,
            customRange: customRange,
            onRangeSelected: onRangeSelected,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _ResponsivePair(
          first: const _ActiveSystems(),
          second: const _EmergingPatterns(),
        ),
        const SizedBox(height: AppSpacing.md),
        _ResponsivePair(
          first: const _CapacityResources(),
          second: const _NotableDiscoveries(),
        ),
      ],
    );
  }
}

class _ResponsivePair extends StatelessWidget {
  const _ResponsivePair({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppBreakpoints.expandedNavigation) {
          return Column(
            children: [
              first,
              const SizedBox(height: AppSpacing.md),
              second,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}

class _LifeSystemsMap extends StatelessWidget {
  const _LifeSystemsMap();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeading(
              title: 'Life Systems Map',
              icon: AppIcons.hub,
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              key: const Key('life-map-empty'),
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadii.input),
                border: Border.all(color: AppColors.border),
              ),
              child: const _InsightEmptyState(
                icon: AppIcons.hub,
                title: 'No systems to map yet',
                message:
                    'Systems, goals, and their relationships will appear here when you create them.',
                actionLabel: 'View systems',
                actionRoute: '/goals?section=systems',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonalRhythm extends StatelessWidget {
  const _PersonalRhythm({
    required this.selectedRange,
    required this.customRange,
    required this.onRangeSelected,
  });

  final RhythmRange selectedRange;
  final DateTimeRange? customRange;
  final ValueChanged<RhythmRange> onRangeSelected;

  @override
  Widget build(BuildContext context) {
    final rangeLabel = customRange == null
        ? 'Custom range'
        : '${MaterialLocalizations.of(context).formatMediumDate(customRange!.start)} – '
              '${MaterialLocalizations.of(context).formatMediumDate(customRange!.end)}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeading(
              title: 'Personal Rhythm',
              icon: AppIcons.trend,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Activity, meaningful work, energy, and flow over time.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.md),
            SingleChildScrollView(
              key: const Key('rhythm-range-scroll'),
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<RhythmRange>(
                key: const Key('rhythm-range-selector'),
                segments: [
                  for (final range in RhythmRange.values)
                    ButtonSegment<RhythmRange>(
                      value: range,
                      label: Text(range.label),
                    ),
                ],
                selected: {selectedRange},
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) onRangeSelected(selection.single);
                },
              ),
            ),
            if (selectedRange == RhythmRange.custom && customRange != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                rangeLabel,
                key: const Key('rhythm-custom-range-label'),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Container(
              key: const Key('rhythm-chart-empty'),
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 156),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadii.input),
                border: Border.all(color: AppColors.border),
              ),
              child: const _InsightEmptyState(
                icon: AppIcons.trend,
                title: 'No rhythm data for this range yet',
                message:
                    'Recorded activity and check-ins will make this view useful.',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                _RhythmDimension(label: 'Activity', icon: AppIcons.activity),
                _RhythmDimension(
                  label: 'Meaningful work',
                  icon: AppIcons.work,
                ),
                _RhythmDimension(label: 'Energy', icon: AppIcons.energy),
                _RhythmDimension(label: 'Flow', icon: AppIcons.flow),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RhythmDimension extends StatelessWidget {
  const _RhythmDimension({required this.label, required this.icon});

  final String label;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.xxs),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _ActiveSystems extends StatelessWidget {
  const _ActiveSystems();

  @override
  Widget build(BuildContext context) {
    return const _InsightSectionCard(
      key: Key('active-systems-section'),
      title: 'Active Systems',
      icon: AppIcons.hub,
      emptyTitle: 'No active systems yet',
      emptyMessage:
          'Systems you create in Goals will be available to inspect here.',
      actionLabel: 'View systems',
      actionRoute: '/goals?section=systems',
    );
  }
}

class _EmergingPatterns extends StatelessWidget {
  const _EmergingPatterns();

  @override
  Widget build(BuildContext context) {
    return const _InsightSectionCard(
      key: Key('emerging-patterns-section'),
      title: 'Emerging Patterns',
      icon: AppIcons.trend,
      emptyTitle: 'No patterns to review yet',
      emptyMessage:
          'Repeated evidence is needed before Hitydes can surface a pattern. Observations and interpretations will remain distinct.',
      actionLabel: 'Explore patterns',
      actionRoute: '/insights?section=patterns',
    );
  }
}

class _CapacityResources extends StatelessWidget {
  const _CapacityResources();

  @override
  Widget build(BuildContext context) {
    return const _InsightSectionCard(
      key: Key('capacity-resources-section'),
      title: 'Capacity & Resources',
      icon: AppIcons.pieChart,
      emptyTitle: 'Capacity is not available yet',
      emptyMessage:
          'Time and resource information will be summarized when it is recorded.',
    );
  }
}

class _NotableDiscoveries extends StatelessWidget {
  const _NotableDiscoveries();

  @override
  Widget build(BuildContext context) {
    return const _InsightSectionCard(
      key: Key('notable-discoveries-section'),
      title: 'Notable Discoveries',
      icon: AppIcons.lightbulb,
      emptyTitle: 'Nothing notable to surface yet',
      emptyMessage:
          'Meaningful changes and discoveries will appear here when there is evidence to review.',
    );
  }
}

class _InsightSectionCard extends StatelessWidget {
  const _InsightSectionCard({
    required this.title,
    required this.icon,
    required this.emptyTitle,
    required this.emptyMessage,
    super.key,
    this.actionLabel,
    this.actionRoute,
  });

  final String title;
  final String icon;
  final String emptyTitle;
  final String emptyMessage;
  final String? actionLabel;
  final String? actionRoute;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeading(title: title, icon: icon),
            const SizedBox(height: AppSpacing.md),
            _InsightEmptyState(
              icon: icon,
              title: emptyTitle,
              message: emptyMessage,
              actionLabel: actionLabel,
              actionRoute: actionRoute,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.icon});

  final String title;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIcon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _InsightEmptyState extends StatelessWidget {
  const _InsightEmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionRoute,
  });

  final String icon;
  final String title;
  final String message;
  final String? actionLabel;
  final String? actionRoute;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(AppRadii.surface),
              ),
              child: SizedBox(
                width: 48,
                height: 48,
                child: AppIcon(icon, color: AppColors.primary, size: 24),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            if (actionLabel != null && actionRoute != null) ...[
              const SizedBox(height: AppSpacing.xs),
              TextButton.icon(
                onPressed: () => context.go(actionRoute!),
                icon: const AppIcon(AppIcons.forward, size: 16),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
