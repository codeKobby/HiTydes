import 'package:flutter_riverpod/flutter_riverpod.dart';

class FirstGoalDraft {
  const FirstGoalDraft({required this.outcome, this.reason = ''});

  final String outcome;
  final String reason;
}

/// Volunteered details held locally until a new account is verified.
class OnboardingDraft {
  const OnboardingDraft({
    this.dateOfBirth,
    this.currentSituations = const {},
    this.otherCurrentSituation = '',
    this.responsibilities = const {},
    this.otherResponsibility = '',
    this.interests = const {},
    this.firstGoal,
  });

  final DateTime? dateOfBirth;
  final Set<String> currentSituations;
  final String otherCurrentSituation;
  final Set<String> responsibilities;
  final String otherResponsibility;
  final Set<String> interests;
  final FirstGoalDraft? firstGoal;

  bool get hasContextAnswers =>
      dateOfBirth != null ||
      currentSituations.isNotEmpty ||
      responsibilities.isNotEmpty ||
      interests.isNotEmpty;

  bool get hasAnswers => hasContextAnswers || firstGoal != null;

  OnboardingDraft contextOnly() => OnboardingDraft(
    dateOfBirth: dateOfBirth,
    currentSituations: currentSituations,
    otherCurrentSituation: otherCurrentSituation,
    responsibilities: responsibilities,
    otherResponsibility: otherResponsibility,
    interests: interests,
  );

  OnboardingDraft copyWith({
    DateTime? dateOfBirth,
    bool clearDateOfBirth = false,
    Set<String>? currentSituations,
    String? otherCurrentSituation,
    Set<String>? responsibilities,
    String? otherResponsibility,
    Set<String>? interests,
    FirstGoalDraft? firstGoal,
    bool clearFirstGoal = false,
  }) {
    return OnboardingDraft(
      dateOfBirth: clearDateOfBirth ? null : dateOfBirth ?? this.dateOfBirth,
      currentSituations: currentSituations ?? this.currentSituations,
      otherCurrentSituation:
          otherCurrentSituation ?? this.otherCurrentSituation,
      responsibilities: responsibilities ?? this.responsibilities,
      otherResponsibility: otherResponsibility ?? this.otherResponsibility,
      interests: interests ?? this.interests,
      firstGoal: clearFirstGoal ? null : firstGoal ?? this.firstGoal,
    );
  }
}

final onboardingDraftProvider =
    NotifierProvider<OnboardingDraftController, OnboardingDraft>(
      OnboardingDraftController.new,
    );

class OnboardingDraftController extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() => const OnboardingDraft();

  void setDateOfBirth(DateTime date) {
    state = state.copyWith(dateOfBirth: date);
  }

  void clearDateOfBirth() {
    state = state.copyWith(clearDateOfBirth: true);
  }

  void toggleCurrentSituation(String value) {
    final next = _toggle(state.currentSituations, value);
    state = state.copyWith(
      currentSituations: next,
      otherCurrentSituation: value == 'Other' && !next.contains('Other')
          ? ''
          : null,
    );
  }

  void setOtherCurrentSituation(String value) {
    state = state.copyWith(otherCurrentSituation: value);
  }

  void toggleResponsibility(String value) {
    final next = _toggle(state.responsibilities, value);
    state = state.copyWith(
      responsibilities: next,
      otherResponsibility: value == 'Other' && !next.contains('Other')
          ? ''
          : null,
    );
  }

  void setOtherResponsibility(String value) {
    state = state.copyWith(otherResponsibility: value);
  }

  void toggleInterest(String value) {
    state = state.copyWith(interests: _toggle(state.interests, value));
  }

  void setFirstGoal({required String outcome, String reason = ''}) {
    state = state.copyWith(
      firstGoal: FirstGoalDraft(outcome: outcome.trim(), reason: reason.trim()),
    );
  }

  void clearFirstGoal() {
    state = state.copyWith(clearFirstGoal: true);
  }

  void clear() {
    state = const OnboardingDraft();
  }

  Set<String> _toggle(Set<String> current, String value) {
    final next = Set<String>.of(current);
    if (!next.add(value)) next.remove(value);
    return Set.unmodifiable(next);
  }
}
