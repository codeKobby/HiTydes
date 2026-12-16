import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../onboarding/domain/onboarding_draft.dart';
import 'data/auth_repository.dart';

class AuthSession {
  const AuthSession({required this.email});

  final String email;
}

final authSessionProvider = StateProvider<AuthSession?>((ref) => null);

/// Holds context only after a new account has completed email verification.
/// The local preview adapter keeps this in memory until backend persistence is
/// available.
final savedInitialContextProvider = StateProvider<OnboardingDraft?>(
  (ref) => null,
);

final verifiedRecoveryEmailProvider = StateProvider<String?>((ref) => null);

void completeAuthentication(WidgetRef ref, AuthResult result) {
  if (result.isNewUser) {
    final draft = ref.read(onboardingDraftProvider);
    ref.read(savedInitialContextProvider.notifier).state = draft.hasAnswers
        ? draft
        : null;
  }

  ref.read(onboardingDraftProvider.notifier).clear();
  ref.read(authSessionProvider.notifier).state = AuthSession(
    email: result.email,
  );
}
