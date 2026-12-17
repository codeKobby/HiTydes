import 'package:material_ui/material_ui.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_tokens.dart';

class OnboardingStepScaffold extends StatelessWidget {
  const OnboardingStepScaffold({
    required this.step,
    required this.stepCount,
    required this.onBack,
    required this.body,
    required this.continueLabel,
    required this.onContinue,
    this.continueKey = const Key('onboarding-continue'),
    this.secondaryAction,
    this.backTooltip = 'Previous step',
    super.key,
  });

  final int step;
  final int stepCount;
  final VoidCallback onBack;
  final Widget body;
  final Widget continueLabel;
  final VoidCallback? onContinue;
  final Key continueKey;
  final Widget? secondaryAction;
  final String backTooltip;

  @override
  Widget build(BuildContext context) {
    final progress = step / stepCount;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                0,
              ),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('onboarding-back'),
                    tooltip: backTooltip,
                    onPressed: onBack,
                    icon: const AppIcon(AppIcons.back),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Semantics(
                      label: 'Onboarding progress',
                      value: 'Step $step of $stepCount',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.feature),
                        child: LinearProgressIndicator(
                          key: const Key('onboarding-progress'),
                          value: progress,
                          minHeight: 8,
                          backgroundColor: AppColors.border,
                          valueColor: const AlwaysStoppedAnimation(
                            AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    'Step $step of $stepCount',
                    key: const Key('onboarding-step-label'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xxl,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: body,
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.sm,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton(
                          key: continueKey,
                          onPressed: onContinue,
                          child: continueLabel,
                        ),
                        if (secondaryAction != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          secondaryAction!,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
