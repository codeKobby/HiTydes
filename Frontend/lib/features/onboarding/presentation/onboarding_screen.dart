import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_tokens.dart';
import '../domain/onboarding_draft.dart';
import '../../auth/presentation/auth_widgets.dart';

const _questionCount = 5;
const _onboardingStepCount = _questionCount + 1;

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({this.initialStep = 0, super.key});

  final int initialStep;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late int _step;
  late final TextEditingController _contextController;

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(0, _questionCount - 1);
    _contextController = TextEditingController();
  }

  @override
  void dispose() {
    _contextController.dispose();
    super.dispose();
  }

  void _continue() {
    if (_step == _questionCount - 1) {
      context.go('/onboarding/preview');
    } else {
      setState(() => _step++);
    }
  }

  void _back() {
    if (_step == 0) {
      context.go('/welcome');
    } else {
      setState(() => _step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(onboardingDraftProvider);
    final progress = (_step + 1) / _onboardingStepCount;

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
                        key: const Key('onboarding-back'),
                        tooltip: _step == 0
                            ? 'Back to welcome'
                            : 'Previous question',
                        onPressed: _back,
                        icon: const AppIcon(AppIcons.back),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(
                                AppRadii.feature,
                              ),
                              child: LinearProgressIndicator(
                                key: const Key('onboarding-progress'),
                                value: progress,
                                minHeight: 4,
                                backgroundColor: AppColors.border,
                                valueColor: const AlwaysStoppedAnimation(
                                  AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Step ${_step + 1} of $_onboardingStepCount',
                                key: const Key('onboarding-step-label'),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: AppColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: _buildQuestion(context, draft),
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
                        key: const Key('onboarding-continue'),
                        onPressed: _continue,
                        child: Text(
                          _step == _questionCount - 1
                              ? 'See your preview'
                              : 'Continue',
                        ),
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

  Widget _buildQuestion(BuildContext context, OnboardingDraft draft) {
    switch (_step) {
      case 0:
        return _dateOfBirthQuestion(context, draft);
      case 1:
        return _multiSelectQuestion(
          title: 'What describes your current situation?',
          supportingText: 'Choose any that fit. You can change these later.',
          options: const [
            'Employed',
            'Studying',
            'Self-employed',
            'Between jobs',
            'Caring for family',
            'Other',
          ],
          selected: draft.currentSituations,
          onSelected: ref
              .read(onboardingDraftProvider.notifier)
              .toggleCurrentSituation,
          keyName: 'onboarding-situations',
        );
      case 2:
        return _multiSelectQuestion(
          title: 'What responsibilities are part of your week?',
          supportingText:
              'Include the commitments your plans should make room for.',
          options: const [
            'Work',
            'School',
            'Family or care',
            'Home',
            'Community',
            'Other',
          ],
          selected: draft.responsibilities,
          onSelected: ref
              .read(onboardingDraftProvider.notifier)
              .toggleResponsibility,
          keyName: 'onboarding-responsibilities',
        );
      case 3:
        return _multiSelectQuestion(
          title: 'Which areas matter to you right now?',
          supportingText: 'There’s no need to set a goal for every area.',
          options: const [
            'Health',
            'Career',
            'Finances',
            'Relationships',
            'Personal growth',
          ],
          selected: draft.interests,
          onSelected: ref.read(onboardingDraftProvider.notifier).toggleInterest,
          keyName: 'onboarding-interests',
        );
      default:
        return _additionalContextQuestion(context, draft);
    }
  }

  Widget _dateOfBirthQuestion(BuildContext context, OnboardingDraft draft) {
    final date = draft.dateOfBirth;
    final label = date == null
        ? 'Add date of birth'
        : MaterialLocalizations.of(context).formatMediumDate(date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your age', style: AppTypography.pageTitle),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Helps us tailor guidance to your life stage.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.textSecondary, height: 1.45),
        ),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton.icon(
          key: const Key('onboarding-date-of-birth'),
          onPressed: () => _pickDate(context),
          icon: const AppIcon(AppIcons.calendar, size: 20),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            foregroundColor: date == null
                ? AppColors.textSecondary
                : AppColors.textPrimary,
            alignment: Alignment.centerLeft,
            minimumSize: const Size.fromHeight(56),
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.input),
            ),
          ),
        ),
        if (date != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const Key('onboarding-clear-date-of-birth'),
              onPressed: ref
                  .read(onboardingDraftProvider.notifier)
                  .clearDateOfBirth,
              child: const Text('Clear date of birth'),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Optional. Saved to your account only after signup.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.textSecondary, height: 1.4),
        ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final current = ref.read(onboardingDraftProvider).dateOfBirth;
    final today = DateTime.now();
    final initial =
        current ?? DateTime(today.year - 25, today.month, today.day);
    final selected = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: 'Select your date of birth',
    );
    if (selected != null) {
      ref.read(onboardingDraftProvider.notifier).setDateOfBirth(selected);
    }
  }

  Widget _multiSelectQuestion({
    required String title,
    required String supportingText,
    required List<String> options,
    required Set<String> selected,
    required ValueChanged<String> onSelected,
    required String keyName,
  }) {
    return Column(
      key: Key(keyName),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTypography.pageTitle),
        const SizedBox(height: AppSpacing.sm),
        Text(
          supportingText,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.textSecondary, height: 1.45),
        ),
        const SizedBox(height: AppSpacing.xl),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final option in options)
              FilterChip(
                label: Text(option),
                selected: selected.contains(option),
                onSelected: (_) => onSelected(option),
                selectedColor: AppColors.primarySubtle,
                checkmarkColor: AppColors.primary,
                side: BorderSide(
                  color: selected.contains(option)
                      ? AppColors.primary
                      : AppColors.border,
                ),
                labelStyle: TextStyle(
                  color: selected.contains(option)
                      ? AppColors.primary
                      : AppColors.textPrimary,
                  fontWeight: selected.contains(option)
                      ? FontWeight.w600
                      : FontWeight.w500,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _additionalContextQuestion(
    BuildContext context,
    OnboardingDraft draft,
  ) {
    if (_contextController.text != draft.additionalContext) {
      _contextController.text = draft.additionalContext;
      _contextController.selection = TextSelection.collapsed(
        offset: _contextController.text.length,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Anything else you’d like us to know?',
          style: AppTypography.pageTitle,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Share only what feels useful. You can leave this blank.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.textSecondary, height: 1.45),
        ),
        const SizedBox(height: AppSpacing.xl),
        AuthTextField(
          key: const Key('onboarding-additional-context'),
          controller: _contextController,
          label: 'Your context',
          hintText: 'For example, a circumstance your plans should consider',
          textInputAction: TextInputAction.newline,
          maxLength: 500,
          maxLines: 5,
          onChanged: ref
              .read(onboardingDraftProvider.notifier)
              .setAdditionalContext,
        ),
      ],
    );
  }
}
