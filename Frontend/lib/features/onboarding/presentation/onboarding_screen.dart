import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/icons/app_icon.dart';
import '../../../core/theme/app_tokens.dart';
import '../domain/onboarding_draft.dart';
import 'onboarding_step_scaffold.dart';

const _questionCount = 4;
const _onboardingStepCount = 7;

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({this.initialStep = 0, super.key});

  final int initialStep;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late int _step;
  late final TextEditingController _otherSituationController;
  late final TextEditingController _otherResponsibilityController;
  var _showOtherError = false;

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(0, _questionCount - 1);
    final draft = ref.read(onboardingDraftProvider);
    _otherSituationController = TextEditingController(
      text: draft.otherCurrentSituation,
    );
    _otherResponsibilityController = TextEditingController(
      text: draft.otherResponsibility,
    );
  }

  @override
  void dispose() {
    _otherSituationController.dispose();
    _otherResponsibilityController.dispose();
    super.dispose();
  }

  void _continue() {
    final draft = ref.read(onboardingDraftProvider);
    final missingSituation =
        _step == 1 &&
        draft.currentSituations.contains('Other') &&
        draft.otherCurrentSituation.trim().isEmpty;
    final missingResponsibility =
        _step == 2 &&
        draft.responsibilities.contains('Other') &&
        draft.otherResponsibility.trim().isEmpty;
    if (missingSituation || missingResponsibility) {
      setState(() => _showOtherError = true);
      return;
    }

    if (_step == _questionCount - 1) {
      context.go('/onboarding/goal-intro');
    } else {
      setState(() {
        _showOtherError = false;
        _step++;
      });
    }
  }

  void _back() {
    if (_step == 0) {
      context.go('/welcome');
    } else {
      setState(() {
        _showOtherError = false;
        _step--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(onboardingDraftProvider);

    return OnboardingStepScaffold(
      step: _step + 1,
      stepCount: _onboardingStepCount,
      onBack: _back,
      backTooltip: _step == 0 ? 'Back to welcome' : 'Previous question',
      body: _buildQuestion(context, draft),
      continueLabel: const Text('Continue'),
      onContinue: _continue,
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
          keyName: 'onboarding-situations',
          onSelected: (option) {
            final removingOther =
                option == 'Other' && draft.currentSituations.contains('Other');
            if (removingOther) _otherSituationController.clear();
            setState(() => _showOtherError = false);
            ref
                .read(onboardingDraftProvider.notifier)
                .toggleCurrentSituation(option);
          },
          otherController: _otherSituationController,
          otherFieldKey: const Key('onboarding-other-situation'),
          otherLabel: 'Describe your situation',
          otherHint: 'For example, a life situation not listed above',
          otherError: _showOtherError,
          onOtherChanged: ref
              .read(onboardingDraftProvider.notifier)
              .setOtherCurrentSituation,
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
          keyName: 'onboarding-responsibilities',
          onSelected: (option) {
            final removingOther =
                option == 'Other' && draft.responsibilities.contains('Other');
            if (removingOther) _otherResponsibilityController.clear();
            setState(() => _showOtherError = false);
            ref
                .read(onboardingDraftProvider.notifier)
                .toggleResponsibility(option);
          },
          otherController: _otherResponsibilityController,
          otherFieldKey: const Key('onboarding-other-responsibility'),
          otherLabel: 'Describe this responsibility',
          otherHint: 'For example, a commitment not listed above',
          otherError: _showOtherError,
          onOtherChanged: ref
              .read(onboardingDraftProvider.notifier)
              .setOtherResponsibility,
        );
      default:
        return _multiSelectQuestion(
          title: 'Which areas matter to you right now?',
          supportingText: 'There is no need to set a goal for every area.',
          options: const [
            'Health',
            'Career',
            'Finances',
            'Relationships',
            'Personal growth',
          ],
          selected: draft.interests,
          keyName: 'onboarding-interests',
          onSelected: ref.read(onboardingDraftProvider.notifier).toggleInterest,
        );
    }
  }

  Widget _dateOfBirthQuestion(BuildContext context, OnboardingDraft draft) {
    final date = draft.dateOfBirth;
    final label = date == null
        ? 'Choose a date'
        : MaterialLocalizations.of(context).formatMediumDate(date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('When were you born?', style: AppTypography.pageTitle),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Your date of birth can help tailor guidance to your life stage. This is optional.',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.textSecondary, height: 1.45),
        ),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton(
          key: const Key('onboarding-date-of-birth'),
          onPressed: () => _pickDate(context),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            alignment: Alignment.centerLeft,
            minimumSize: const Size.fromHeight(68),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
          ),
          child: Row(
            children: [
              const AppIcon(AppIcons.calendar, size: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Date of birth',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(label, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              const AppIcon(AppIcons.chevronRight, size: 18),
            ],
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
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final current = ref.read(onboardingDraftProvider).dateOfBirth;
    final today = DateUtils.dateOnly(DateTime.now());
    final initial =
        current ?? DateTime(today.year - 25, today.month, today.day);
    final selected = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(today) ? today : initial,
      firstDate: DateTime(1900),
      lastDate: today,
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Choose your date of birth',
      confirmText: 'Use date',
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
    TextEditingController? otherController,
    Key? otherFieldKey,
    String? otherLabel,
    String? otherHint,
    bool otherError = false,
    ValueChanged<String>? onOtherChanged,
  }) {
    final showsOther = selected.contains('Other') && otherController != null;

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
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 480 ? 3 : 2;
            return GridView.builder(
              key: Key('$keyName-grid'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: options.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisExtent: 76,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisSpacing: AppSpacing.sm,
              ),
              itemBuilder: (context, index) {
                final option = options[index];
                final isSelected = selected.contains(option);
                return _OnboardingOptionTile(
                  key: Key('$keyName-option-$index'),
                  label: option,
                  selected: isSelected,
                  onTap: () => onSelected(option),
                );
              },
            );
          },
        ),
        if (showsOther) ...[
          const SizedBox(height: AppSpacing.md),
          TextField(
            key: otherFieldKey,
            controller: otherController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (value) {
              onOtherChanged?.call(value);
              if (value.trim().isNotEmpty && otherError) {
                setState(() => _showOtherError = false);
              }
            },
            decoration: InputDecoration(
              labelText: otherLabel,
              hintText: otherHint,
              errorText: otherError
                  ? 'Add a description, or remove “Other” to continue.'
                  : null,
            ),
          ),
        ],
      ],
    );
  }
}

class _OnboardingOptionTile extends StatelessWidget {
  const _OnboardingOptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? AppColors.primary : AppColors.border;

    return Semantics(
      button: true,
      label: label,
      toggled: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.surface),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.primarySubtle : AppColors.surface,
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(AppRadii.surface),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: selected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check,
                          size: 16,
                          color: AppColors.surface,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
