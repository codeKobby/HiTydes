import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_tokens.dart';
import '../domain/onboarding_draft.dart';

class OnboardingPreviewScreen extends ConsumerWidget {
  const OnboardingPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(onboardingDraftProvider);
    final localizations = MaterialLocalizations.of(context);
    final details = <(String, String)>[];

    if (draft.dateOfBirth case final date?) {
      details.add(('Date of birth', localizations.formatMediumDate(date)));
    }
    if (draft.currentSituations.isNotEmpty) {
      details.add(('Current situation', draft.currentSituations.join(', ')));
    }
    if (draft.responsibilities.isNotEmpty) {
      details.add(('Responsibilities', draft.responsibilities.join(', ')));
    }
    if (draft.interests.isNotEmpty) {
      details.add(('Areas that matter', draft.interests.join(', ')));
    }
    if (draft.additionalContext.trim().isNotEmpty) {
      details.add(('Additional context', draft.additionalContext.trim()));
    }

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
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        key: const Key('preview-back-welcome'),
                        tooltip: 'Back to welcome',
                        onPressed: () => context.go('/welcome'),
                        icon: const AppIcon(AppIcons.back),
                      ),
                      const Spacer(),
                      IconButton(
                        key: const Key('onboarding-edit'),
                        tooltip: 'Edit answers',
                        onPressed: () => context.go('/onboarding?step=0'),
                        icon: const AppIcon(AppIcons.edit),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.feature),
                    child: const LinearProgressIndicator(
                      key: Key('onboarding-progress'),
                      value: 1,
                      minHeight: 4,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation(AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Step 6 of 6',
                      key: Key('onboarding-step-label'),
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'A better approach starts with your real life.',
                          style: AppTypography.pageTitle.copyWith(height: 1.25),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Hitydes helps keep responsibilities in view, clarify what matters, and adapt plans as life changes.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textSecondary,
                                height: 1.5,
                              ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        _SupportLine(
                          icon: AppIcons.taskList,
                          text: 'Keep your real commitments in view',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _SupportLine(
                          icon: AppIcons.flag,
                          text: 'Clarify what you want to change',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _SupportLine(
                          icon: AppIcons.flow,
                          text: 'Adjust your approach as you learn',
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          draft.hasAnswers
                              ? 'Your answers are a starting point. You can correct or add context later.'
                              : 'You can add personal context later, whenever it becomes useful.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.textSecondary,
                                height: 1.45,
                              ),
                        ),
                        if (details.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            'What you shared',
                            style: AppTypography.sectionHeading.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              border: Border.all(color: AppColors.border),
                              borderRadius: BorderRadius.circular(
                                AppRadii.surface,
                              ),
                            ),
                            child: Column(
                              children: [
                                for (
                                  var index = 0;
                                  index < details.length;
                                  index++
                                ) ...[
                                  _ContextDetail(
                                    label: details[index].$1,
                                    value: details[index].$2,
                                  ),
                                  if (index != details.length - 1)
                                    const Divider(height: AppSpacing.xl),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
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
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton(
                        key: const Key('onboarding-create-account'),
                        onPressed: () => context.go('/auth/sign-up'),
                        child: const Text('Create your account'),
                      ),
                    ],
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

class _SupportLine extends StatelessWidget {
  const _SupportLine({required this.icon, required this.text});

  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIcon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textPrimary, height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _ContextDetail extends StatelessWidget {
  const _ContextDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textPrimary, height: 1.4),
          ),
        ],
      ),
    );
  }
}
