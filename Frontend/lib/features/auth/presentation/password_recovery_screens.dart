import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../auth_state.dart';
import '../data/auth_repository.dart';
import 'auth_widgets.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({this.initialEmail = '', super.key});

  final String initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _emailController = TextEditingController(
    text: widget.initialEmail,
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final email = _emailController.text.trim();
    try {
      await ref
          .read(authRepositoryProvider)
          .sendCode(email: email, purpose: AuthCodePurpose.passwordRecovery);
      if (!mounted) return;
      context.go(authLocation('/auth/recovery-code', {'email': email}));
    } on AuthRepositoryException catch (error) {
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageScaffold(
      title: 'Reset your password',
      subtitle: 'Enter the email address on your account to continue.',
      content: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTextField(
              key: const Key('recovery-email'),
              controller: _emailController,
              label: 'Email address',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              validator: validateEmail,
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              AuthErrorText(message: _error!),
            ],
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              key: const Key('recovery-send-code'),
              onPressed: _busy ? null : _sendCode,
              child: _busy
                  ? const AuthButtonProgress()
                  : const Text('Continue'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              key: const Key('recovery-back-to-signin'),
              onPressed: _busy ? null : () => context.go('/auth/sign-in'),
              child: const Text('Back to sign in'),
            ),
          ],
        ),
      ),
    );
  }
}

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    if (!_formKey.currentState!.validate()) return;
    final email = ref.read(verifiedRecoveryEmailProvider);
    if (email == null) {
      context.go('/auth/forgot-password');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .updatePassword(email: email, password: _passwordController.text);
      if (!mounted) return;
      ref.read(verifiedRecoveryEmailProvider.notifier).state = null;
      context.go('/auth/sign-in');
    } on AuthRepositoryException catch (error) {
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageScaffold(
      title: 'Choose a new password',
      subtitle: 'Use at least 8 characters, then sign in with it.',
      content: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTextField(
              key: const Key('reset-password'),
              controller: _passwordController,
              label: 'New password',
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              validator: validatePassword,
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              key: const Key('reset-password-confirm'),
              controller: _confirmController,
              label: 'Confirm new password',
              obscureText: _obscureConfirm,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              validator: (value) {
                if ((value ?? '').isEmpty) return 'Confirm your password.';
                if (value != _passwordController.text) {
                  return 'The passwords do not match.';
                }
                return null;
              },
              suffixIcon: IconButton(
                tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              AuthErrorText(message: _error!),
            ],
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              key: const Key('reset-password-submit'),
              onPressed: _busy ? null : _updatePassword,
              child: _busy
                  ? const AuthButtonProgress()
                  : const Text('Save password'),
            ),
          ],
        ),
      ),
    );
  }
}
