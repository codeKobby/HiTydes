import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Optional, user-reported context collected before account creation.
class OnboardingDraft {
  const OnboardingDraft({
    this.dateOfBirth,
    this.currentSituations = const {},
    this.responsibilities = const {},
    this.interests = const {},
    this.additionalContext = '',
  });

  final DateTime? dateOfBirth;
  final Set<String> currentSituations;
  final Set<String> responsibilities;
  final Set<String> interests;
  final String additionalContext;

  bool get hasAnswers =>
      dateOfBirth != null ||
      currentSituations.isNotEmpty ||
      responsibilities.isNotEmpty ||
      interests.isNotEmpty ||
      additionalContext.trim().isNotEmpty;

  OnboardingDraft copyWith({
    DateTime? dateOfBirth,
    bool clearDateOfBirth = false,
    Set<String>? currentSituations,
    Set<String>? responsibilities,
    Set<String>? interests,
    String? additionalContext,
  }) {
    return OnboardingDraft(
      dateOfBirth: clearDateOfBirth ? null : dateOfBirth ?? this.dateOfBirth,
      currentSituations: currentSituations ?? this.currentSituations,
      responsibilities: responsibilities ?? this.responsibilities,
      interests: interests ?? this.interests,
      additionalContext: additionalContext ?? this.additionalContext,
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
    state = state.copyWith(
      currentSituations: _toggle(state.currentSituations, value),
    );
  }

  void toggleResponsibility(String value) {
    state = state.copyWith(
      responsibilities: _toggle(state.responsibilities, value),
    );
  }

  void toggleInterest(String value) {
    state = state.copyWith(interests: _toggle(state.interests, value));
  }

  void setAdditionalContext(String value) {
    state = state.copyWith(additionalContext: value);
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
