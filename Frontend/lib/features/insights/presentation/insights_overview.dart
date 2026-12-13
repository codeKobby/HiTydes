import 'package:hitydes/core/icons/app_icon.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';

class InsightsOverview extends StatelessWidget {
  const InsightsOverview({required this.onCreateGoal, super.key});

  final VoidCallback onCreateGoal;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _InsightsIllustration(),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'No insights yet',
            key: const Key('insights-empty-title'),
            textAlign: TextAlign.center,
            style: AppTypography.sectionHeading.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            "See the patterns behind your progress, understand what's influencing it, and discover what might need to change.",
            key: const Key('insights-empty-description'),
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            key: const Key('insights-create-goal'),
            onPressed: onCreateGoal,
            icon: const AppIcon(
              AppIcons.add,
              color: AppColors.surface,
              size: 18,
            ),
            label: const Text('Create a goal'),
          ),
        ],
      ),
    );
  }
}

class _InsightsIllustration extends StatelessWidget {
  const _InsightsIllustration();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        key: const Key('insights-empty-illustration'),
        width: 176,
        height: 152,
        child: const CustomPaint(painter: _PatternLensPainter()),
      ),
    );
  }
}

class _PatternLensPainter extends CustomPainter {
  const _PatternLensPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.43, size.height * 0.43);

    canvas.drawCircle(center, 57, Paint()..color = AppColors.primarySubtle);

    final handle = Paint()
      ..color = AppColors.secondary
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center + const Offset(28, 29),
      center + const Offset(55, 56),
      handle,
    );

    final lens = Path()..addOval(Rect.fromCircle(center: center, radius: 39));
    canvas.drawShadow(lens, AppColors.shadow, 8, true);
    canvas.drawPath(lens, Paint()..color = AppColors.surface);
    canvas.drawPath(
      lens,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final patternLine = Paint()
      ..color = AppColors.secondary
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final pattern = Path()
      ..moveTo(center.dx - 22, center.dy + 12)
      ..quadraticBezierTo(
        center.dx - 9,
        center.dy - 22,
        center.dx + 1,
        center.dy - 5,
      )
      ..quadraticBezierTo(
        center.dx + 13,
        center.dy + 15,
        center.dx + 23,
        center.dy - 2,
      );
    canvas.drawPath(pattern, patternLine);

    final nodePaint = Paint()..color = AppColors.primary;
    for (final point in [
      center + const Offset(-22, 12),
      center + const Offset(1, -5),
      center + const Offset(23, -2),
    ]) {
      canvas.drawCircle(point, 4, nodePaint);
      canvas.drawCircle(point, 1.5, Paint()..color = AppColors.surface);
    }

    final sparkleCenter = Offset(size.width * 0.81, size.height * 0.2);
    final sparkle = Path()
      ..moveTo(sparkleCenter.dx, sparkleCenter.dy - 7)
      ..quadraticBezierTo(
        sparkleCenter.dx + 1,
        sparkleCenter.dy - 1,
        sparkleCenter.dx + 7,
        sparkleCenter.dy,
      )
      ..quadraticBezierTo(
        sparkleCenter.dx + 1,
        sparkleCenter.dy + 1,
        sparkleCenter.dx,
        sparkleCenter.dy + 7,
      )
      ..quadraticBezierTo(
        sparkleCenter.dx - 1,
        sparkleCenter.dy + 1,
        sparkleCenter.dx - 7,
        sparkleCenter.dy,
      )
      ..quadraticBezierTo(
        sparkleCenter.dx - 1,
        sparkleCenter.dy - 1,
        sparkleCenter.dx,
        sparkleCenter.dy - 7,
      )
      ..close();
    canvas.drawPath(sparkle, Paint()..color = AppColors.primary);
    canvas.drawCircle(
      Offset(size.width * 0.18, size.height * 0.76),
      3,
      Paint()..color = AppColors.secondary,
    );
  }

  @override
  bool shouldRepaint(covariant _PatternLensPainter oldDelegate) => false;
}
