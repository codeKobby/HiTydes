import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_tokens.dart';
import '../domain/onboarding_draft.dart';
import 'onboarding_step_scaffold.dart';

class OnboardingPreviewScreen extends ConsumerWidget {
  const OnboardingPreviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(onboardingDraftProvider);
    final details = _contextDetails(draft, MaterialLocalizations.of(context));
    final goal = draft.firstGoal;

    return OnboardingStepScaffold(
      step: 7,
      stepCount: 7,
      onBack: () => context.go(
        goal == null ? '/onboarding/goal-intro' : '/onboarding/goal',
      ),
      backTooltip: goal == null
          ? 'Back to goal introduction'
          : 'Back to goal setup',
      body: Column(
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
                ?.copyWith(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: AppSpacing.xl),
          const _SupportLine(
            icon: AppIcons.taskList,
            text: 'Keep your real commitments in view',
          ),
          const SizedBox(height: AppSpacing.md),
          const _SupportLine(
            icon: AppIcons.flag,
            text: 'Clarify what you want to change',
          ),
          const SizedBox(height: AppSpacing.md),
          const _SupportLine(
            icon: AppIcons.flow,
            text: 'Adjust your approach as you learn',
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            draft.hasAnswers
                ? 'These answers are a starting point. You can edit them now or later.'
                : 'You can add personal details and goals later, whenever they become useful.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary, height: 1.45),
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            _ReviewSection(
              title: 'What you shared',
              action: TextButton(
                key: const Key('onboarding-edit-answers'),
                onPressed: () => context.go('/onboarding?step=0'),
                child: const Text('Edit'),
              ),
              children: [
                for (var index = 0; index < details.length; index++) ...[
                  _ContextDetail(
                    label: details[index].$1,
                    value: details[index].$2,
                  ),
                  if (index != details.length - 1)
                    const Divider(height: AppSpacing.xl),
                ],
              ],
            ),
          ],
          if (goal != null) ...[
            const SizedBox(height: AppSpacing.md),
            _ReviewSection(
              title: 'Your first goal',
              action: TextButton(
                key: const Key('onboarding-edit-goal'),
                onPressed: () => context.go('/onboarding/goal'),
                child: const Text('Edit'),
              ),
              children: [
                _ContextDetail(label: 'Outcome', value: goal.outcome),
                if (goal.reason.trim().isNotEmpty) ...[
                  const Divider(height: AppSpacing.xl),
                  _ContextDetail(label: 'Why it matters', value: goal.reason),
                ],
              ],
            ),
          ],
          if (goal == null) ...[
            const SizedBox(height: AppSpacing.md),
            TextButton(
              key: const Key('onboarding-add-goal-from-preview'),
              onPressed: () => context.go('/onboarding/goal-intro'),
              child: const Text('Add a first goal'),
            ),
          ],
        ],
      ),
      continueKey: const Key('onboarding-create-account'),
      continueLabel: const Text('Create your account'),
      onContinue: () => context.go('/auth/sign-up'),
    );
  }
}

List<(String, String)> _contextDetails(
  OnboardingDraft draft,
  MaterialLocalizations localizations,
) {
  final details = <(String, String)>[];

  if (draft.dateOfBirth case final date?) {
    details.add(('Date of birth', localizations.formatMediumDate(date)));
  }

  final situations = _withOtherDescription(
    draft.currentSituations,
    draft.otherCurrentSituation,
  );
  if (situations.isNotEmpty) {
    details.add(('Current situation', situations.join(', ')));
  }

  final responsibilities = _withOtherDescription(
    draft.responsibilities,
    draft.otherResponsibility,
  );
  if (responsibilities.isNotEmpty) {
    details.add(('Responsibilities', responsibilities.join(', ')));
  }

  if (draft.interests.isNotEmpty) {
    details.add(('Areas that matter', draft.interests.join(', ')));
  }
  return details;
}

List<String> _withOtherDescription(Set<String> values, String description) {
  final result = values.where((value) => value != 'Other').toList();
  if (values.contains('Other') && description.trim().isNotEmpty) {
    result.add('Other: ${description.trim()}');
  }
  return result;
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

class _ReviewSection extends StatelessWidget {
  const _ReviewSection({
    required this.title,
    required this.action,
    required this.children,
  });

  final String title;
  final Widget action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: AppTypography.sectionHeading)),
            action,
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadii.surface),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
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
