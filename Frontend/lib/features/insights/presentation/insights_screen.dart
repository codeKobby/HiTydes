import 'package:material_ui/material_ui.dart';
import 'package:hitydes/core/icons/app_icon.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_tokens.dart';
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

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({required this.section, super.key});

  final InsightsSection section;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  RhythmRange _selectedRange = RhythmRange.week;
  DateTimeRange? _customRange;

  Future<void> _selectRange(RhythmRange range) async {
    if (range != RhythmRange.custom) {
      setState(() {
        _selectedRange = range;
      });
      return;
    }

    final today = DateUtils.dateOnly(DateTime.now());
    final selectedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: today,
      currentDate: today,
      initialDateRange:
          _customRange ??
          DateTimeRange(
            start: today.subtract(const Duration(days: 6)),
            end: today,
          ),
      helpText: 'Select a rhythm date range',
    );
    if (selectedRange == null || !mounted) return;

    setState(() {
      _selectedRange = RhythmRange.custom;
      _customRange = selectedRange;
    });
  }

  void _selectSection(InsightsSection section) {
    context.go('/insights?section=${section.value}');
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: ListView(
          key: const PageStorageKey<String>('insights-scroll'),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          children: [
            const _InsightsHeader(),
            const SizedBox(height: AppSpacing.md),
            _InsightsSectionNavigation(
              selected: widget.section,
              onSelected: _selectSection,
            ),
            const SizedBox(height: AppSpacing.xl),
            switch (widget.section) {
              InsightsSection.overview => InsightsOverview(
                selectedRange: _selectedRange,
                customRange: _customRange,
                onRangeSelected: _selectRange,
              ),
              InsightsSection.systems => const _InsightDestination(
                title: 'Systems',
                subtitle:
                    'Explore system structures, relationships, and changes over time.',
                emptyTitle: 'No systems to explore yet',
                emptyMessage:
                    'Create a system in Goals to see its structure and history here.',
                icon: AppIcons.hub,
                showSystemsAction: true,
              ),
              InsightsSection.patterns => const _InsightDestination(
                title: 'Patterns',
                subtitle:
                    'Review recurring behaviour alongside the evidence behind it.',
                emptyTitle: 'No patterns to review yet',
                emptyMessage:
                    'Patterns need repeated activity or context evidence. Observations and interpretations will be shown separately.',
                icon: AppIcons.trend,
              ),
            },
          ],
        ),
      ),
    );
  }
}

class _InsightsHeader extends StatelessWidget {
  const _InsightsHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Insights',
          key: const Key('insights-title'),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Explore the systems, rhythms, and conditions shaping your life.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _InsightsSectionNavigation extends StatelessWidget {
  const _InsightsSectionNavigation({
    required this.selected,
    required this.onSelected,
  });

  final InsightsSection selected;
  final ValueChanged<InsightsSection> onSelected;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<InsightsSection>(
      key: const Key('insights-section-navigation'),
      segments: [
        for (final section in InsightsSection.values)
          ButtonSegment<InsightsSection>(
            value: section,
            label: Text(section.label),
          ),
      ],
      selected: {selected},
      showSelectedIcon: false,
      onSelectionChanged: (selection) {
        if (selection.isNotEmpty) onSelected(selection.single);
      },
    );
  }
}

class _InsightDestination extends StatelessWidget {
  const _InsightDestination({
    required this.title,
    required this.subtitle,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.icon,
    this.showSystemsAction = false,
  });

  final String title;
  final String subtitle;
  final String emptyTitle;
  final String emptyMessage;
  final String icon;
  final bool showSystemsAction;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            subtitle,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: _InsightEmptyState(
                icon: icon,
                title: emptyTitle,
                message: emptyMessage,
                actionLabel: showSystemsAction ? 'Go to Goals systems' : null,
                onAction: showSystemsAction
                    ? () => context.go('/goals?section=systems')
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightEmptyState extends StatelessWidget {
  const _InsightEmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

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
                width: 56,
                height: 56,
                child: AppIcon(icon, color: AppColors.primary, size: 28),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.md),
              TextButton.icon(
                onPressed: onAction,
                icon: const AppIcon(AppIcons.forward, size: 18),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
