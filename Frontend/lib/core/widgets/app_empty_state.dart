import 'package:hitydes/core/icons/app_icon.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.title,
    required this.description,
    required this.illustration,
    this.note,
    this.action,
    this.titleKey,
    this.descriptionKey,
    super.key,
  });

  final String title;
  final String description;
  final Widget illustration;
  final String? note;
  final AppEmptyStateAction? action;
  final Key? titleKey;
  final Key? descriptionKey;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(child: illustration),
            const SizedBox(height: AppSpacing.xl),
            Text(
              title,
              key: titleKey,
              textAlign: TextAlign.center,
              style: AppTypography.sectionHeading.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              description,
              key: descriptionKey,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (note != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                note!,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                key: action!.key,
                onPressed: action!.onPressed,
                icon: AppIcon(action!.icon, color: AppColors.surface, size: 18),
                label: Text(action!.label),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppEmptyStateAction {
  const AppEmptyStateAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.key,
  });

  final String label;
  final String icon;
  final VoidCallback onPressed;
  final Key? key;
}
