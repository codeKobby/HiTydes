import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthCodePurpose { emailConfirmation, passwordRecovery }

enum SocialAuthProvider { apple, google }

class AuthResult {
  const AuthResult({required this.email, required this.isNewUser});

  final String email;
  final bool isNewUser;
}

class AuthRepositoryException implements Exception {
  const AuthRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class AuthRepository {
  Future<AuthResult> createAccount({
    required String email,
    required String password,
  });

  Future<AuthResult> signInWithPassword({
    required String email,
    required String password,
  });

  Future<void> sendCode({
    required String email,
    required AuthCodePurpose purpose,
  });

  Future<AuthResult> verifyEmailCode({
    required String email,
    required String code,
  });

  Future<void> verifyRecoveryCode({
    required String email,
    required String code,
  });

  Future<void> updatePassword({
    required String email,
    required String password,
  });

  Future<AuthResult> continueWithProvider({
    required SocialAuthProvider provider,
    required bool isSignUp,
  });

  Future<AuthResult?> restoreSession();
}

/// A local adapter keeps the screens navigable until a real auth service is
/// connected. It never sends email or contacts an identity provider.
class LocalPreviewAuthRepository implements AuthRepository {
  final Set<String> _registeredEmails = {};
  final Set<String> _pendingSignups = {};
  final Set<String> _pendingRecovery = {};
  final Set<String> _verifiedRecovery = {};

  @override
  Future<AuthResult> createAccount({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (_registeredEmails.contains(normalizedEmail)) {
      throw const AuthRepositoryException(
        'An account preview already uses this email. Try signing in instead.',
      );
    }
    if (password.length < 8) {
      throw const AuthRepositoryException(
        'Use at least 8 characters for your password.',
      );
    }
    _pendingSignups.add(normalizedEmail);
    return AuthResult(email: normalizedEmail, isNewUser: true);
  }

  @override
  Future<AuthResult> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || password.isEmpty) {
      throw const AuthRepositoryException('Enter your email and password.');
    }
    return AuthResult(email: normalizedEmail, isNewUser: false);
  }

  @override
  Future<void> sendCode({
    required String email,
    required AuthCodePurpose purpose,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      throw const AuthRepositoryException('Enter a valid email address.');
    }
    if (purpose == AuthCodePurpose.emailConfirmation &&
        !_pendingSignups.contains(normalizedEmail)) {
      throw const AuthRepositoryException(
        'This sign-up preview has expired. Start again to request a new code.',
      );
    }
    if (purpose == AuthCodePurpose.passwordRecovery) {
      _pendingRecovery.add(normalizedEmail);
    }
  }

  @override
  Future<AuthResult> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    _validateCode(code);
    if (!_pendingSignups.remove(normalizedEmail)) {
      throw const AuthRepositoryException(
        'This sign-up preview has expired. Start again to request a new code.',
      );
    }
    _registeredEmails.add(normalizedEmail);
    return AuthResult(email: normalizedEmail, isNewUser: true);
  }

  @override
  Future<void> verifyRecoveryCode({
    required String email,
    required String code,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    _validateCode(code);
    if (!_pendingRecovery.remove(normalizedEmail)) {
      throw const AuthRepositoryException(
        'This recovery preview has expired. Request a new code.',
      );
    }
    _verifiedRecovery.add(normalizedEmail);
  }

  @override
  Future<void> updatePassword({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!_verifiedRecovery.remove(normalizedEmail)) {
      throw const AuthRepositoryException(
        'Verify your recovery code before changing your password.',
      );
    }
    if (password.length < 8) {
      throw const AuthRepositoryException(
        'Use at least 8 characters for your password.',
      );
    }
  }

  @override
  Future<AuthResult> continueWithProvider({
    required SocialAuthProvider provider,
    required bool isSignUp,
  }) async {
    final email = '${provider.name}.preview@hitydes.local';
    return AuthResult(email: email, isNewUser: isSignUp);
  }

  @override
  Future<AuthResult?> restoreSession() async => null;

  void _validateCode(String code) {
    if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      throw const AuthRepositoryException('Enter the 6-digit code.');
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => LocalPreviewAuthRepository(),
);
