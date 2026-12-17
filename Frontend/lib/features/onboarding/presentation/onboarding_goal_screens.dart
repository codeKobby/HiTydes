import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_tokens.dart';
import '../domain/onboarding_draft.dart';
import 'onboarding_step_scaffold.dart';

const _onboardingStepCount = 7;

class OnboardingGoalIntroScreen extends StatelessWidget {
  const OnboardingGoalIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingStepScaffold(
      step: 5,
      stepCount: _onboardingStepCount,
      onBack: () => context.go('/onboarding?step=3'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primarySubtle,
              shape: BoxShape.circle,
            ),
            child: const AppIcon(AppIcons.flag, size: 28),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Let’s start with a goal.', style: AppTypography.pageTitle),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'What is one change or outcome you would like to work toward? A rough idea is enough to begin.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.md),
          Text(
            'You can refine it over time, or come back to it later.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textSecondary, height: 1.45),
          ),
        ],
      ),
      continueKey: const Key('onboarding-goal-start'),
      continueLabel: const Text('Start creating a goal'),
      onContinue: () => context.go('/onboarding/goal'),
      secondaryAction: TextButton(
        key: const Key('onboarding-goal-defer'),
        onPressed: () => context.go('/onboarding/preview'),
        child: const Text('Do this later'),
      ),
      backTooltip: 'Back to basic questions',
    );
  }
}

class OnboardingGoalSetupScreen extends ConsumerStatefulWidget {
  const OnboardingGoalSetupScreen({super.key});

  @override
  ConsumerState<OnboardingGoalSetupScreen> createState() =>
      _OnboardingGoalSetupScreenState();
}

class _OnboardingGoalSetupScreenState
    extends ConsumerState<OnboardingGoalSetupScreen> {
  late final TextEditingController _outcomeController;
  late final TextEditingController _reasonController;
  var _showOutcomeError = false;

  @override
  void initState() {
    super.initState();
    final goal = ref.read(onboardingDraftProvider).firstGoal;
    _outcomeController = TextEditingController(text: goal?.outcome ?? '');
    _reasonController = TextEditingController(text: goal?.reason ?? '');
  }

  @override
  void dispose() {
    _outcomeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _continue() {
    final outcome = _outcomeController.text.trim();
    if (outcome.isEmpty) {
      setState(() => _showOutcomeError = true);
      return;
    }

    ref
        .read(onboardingDraftProvider.notifier)
        .setFirstGoal(outcome: outcome, reason: _reasonController.text);
    context.go('/onboarding/preview');
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingStepScaffold(
      step: 6,
      stepCount: _onboardingStepCount,
      onBack: () => context.go('/onboarding/goal-intro'),
      backTooltip: 'Back to goal introduction',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'What would you like to work toward?',
            style: AppTypography.pageTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Start with the outcome that matters to you. You can make it more specific later.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: AppSpacing.xl),
          TextField(
            key: const Key('onboarding-goal-outcome'),
            controller: _outcomeController,
            autofocus: true,
            maxLength: 140,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (value) {
              if (value.trim().isNotEmpty && _showOutcomeError) {
                setState(() => _showOutcomeError = false);
              }
            },
            decoration: InputDecoration(
              labelText: 'What outcome do you want?',
              hintText: 'For example, make more time for reading',
              counterText: '',
              errorText: _showOutcomeError
                  ? 'Add an outcome to continue.'
                  : null,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: const Key('onboarding-goal-reason'),
            controller: _reasonController,
            maxLines: 3,
            maxLength: 240,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              labelText: 'Why does it matter? (optional)',
              hintText: 'Add a reason if one comes to mind',
              counterText: '',
            ),
          ),
        ],
      ),
      continueKey: const Key('onboarding-goal-save'),
      continueLabel: const Text('Review onboarding'),
      onContinue: _continue,
    );
  }
}
