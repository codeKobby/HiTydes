import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:hitydes/core/icons/app_icon.dart';

import '../../../core/theme/app_tokens.dart';
import 'insights_controller.dart';

class InsightsOverview extends StatelessWidget {
  const InsightsOverview({required this.summary, super.key});

  final InsightsSummary summary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final mapWidth = constraints.maxWidth < 560
            ? constraints.maxWidth
            : 560.0;

        return Center(
          child: SizedBox(
            width: mapWidth,
            child: _InsightsMap(summary: summary),
          ),
        );
      },
    );
  }
}

class _InsightsMap extends StatelessWidget {
  const _InsightsMap({required this.summary});

  final InsightsSummary summary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 224,
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _InsightsLinks())),
          Column(
            children: [
              SizedBox(
                height: 104,
                child: Row(
                  children: [
                    Expanded(
                      child: _SourceNode(
                        key: const ValueKey('insights-source-goals'),
                        label: 'Goals',
                        value: summary.goalCount.toString(),
                        icon: AppIcons.flag,
                        onTap: () => context.go('/goals'),
                      ),
                    ),
                    Expanded(
                      child: _SourceNode(
                        key: const ValueKey('insights-source-systems'),
                        label: 'Systems',
                        value: '—',
                        icon: AppIcons.hub,
                        onTap: () => context.go('/goals?section=systems'),
                      ),
                    ),
                    Expanded(
                      child: _SourceNode(
                        key: const ValueKey('insights-source-tasks'),
                        label: 'Tasks',
                        value: summary.taskCount.toString(),
                        icon: AppIcons.taskList,
                        onTap: () => context.go('/tasks?filter=all'),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              const _DiscoveryNode(),
            ],
          ),
        ],
      ),
    );
  }
}

class _SourceNode extends StatelessWidget {
  const _SourceNode({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final String icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.surface),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.primarySubtle,
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Center(
                  child: AppIcon(icon, color: AppColors.primary, size: 19),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscoveryNode extends StatelessWidget {
  const _DiscoveryNode();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 68,
      child: Column(
        children: [
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.primarySubtle,
              shape: BoxShape.circle,
            ),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: AppIcon(
                  AppIcons.insights,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'No discoveries yet',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightsLinks extends CustomPainter {
  const _InsightsLinks();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final merge = Offset(size.width / 2, 132);
    final discovery = Offset(size.width / 2, 154);

    canvas.drawPath(
      Path()
        ..moveTo(size.width / 6, 101)
        ..quadraticBezierTo(size.width / 3, 116, merge.dx, merge.dy),
      paint,
    );
    canvas.drawLine(Offset(size.width / 2, 101), merge, paint);
    canvas.drawPath(
      Path()
        ..moveTo(size.width * 5 / 6, 101)
        ..quadraticBezierTo(size.width * 2 / 3, 116, merge.dx, merge.dy),
      paint,
    );
    canvas.drawLine(merge, discovery, paint);
    canvas.drawCircle(merge, 2.5, Paint()..color = AppColors.secondary);
  }

  @override
  bool shouldRepaint(covariant _InsightsLinks oldDelegate) => false;
}
