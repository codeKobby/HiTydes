import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../auth_state.dart';
import '../data/auth_repository.dart';
import 'auth_widgets.dart';

class EmailCodeScreen extends ConsumerStatefulWidget {
  const EmailCodeScreen({
    required this.email,
    required this.purpose,
    super.key,
  });

  final String email;
  final AuthCodePurpose purpose;

  @override
  ConsumerState<EmailCodeScreen> createState() => _EmailCodeScreenState();
}

class _EmailCodeScreenState extends ConsumerState<EmailCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _message;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    try {
      final repository = ref.read(authRepositoryProvider);
      if (widget.purpose == AuthCodePurpose.emailConfirmation) {
        final result = await repository.verifyEmailCode(
          email: widget.email,
          code: _codeController.text,
        );
        if (!mounted) return;
        completeAuthentication(ref, result);
      } else {
        await repository.verifyRecoveryCode(
          email: widget.email,
          code: _codeController.text,
        );
        if (!mounted) return;
        ref.read(verifiedRecoveryEmailProvider.notifier).state = widget.email;
        context.go('/auth/reset-password');
      }
    } on AuthRepositoryException catch (error) {
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .sendCode(email: widget.email, purpose: widget.purpose);
      if (!mounted) return;
      setState(() {
        _codeController.clear();
        _message = 'The preview code step has been restarted.';
      });
    } on AuthRepositoryException catch (error) {
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isConfirmation = widget.purpose == AuthCodePurpose.emailConfirmation;
    final title = isConfirmation ? 'Confirm your email' : 'Enter your code';
    final subtitle = isConfirmation
        ? 'Verify ${widget.email} to finish creating your account.'
        : 'Enter the recovery code for ${widget.email}.';

    return AuthPageScaffold(
      title: title,
      subtitle: subtitle,
      content: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Email delivery is not connected in this preview. Enter any 6-digit code to continue.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary, height: 1.45),
            ),
            const SizedBox(height: AppSpacing.xl),
            AuthTextField(
              key: const Key('auth-email-code'),
              controller: _codeController,
              label: '6-digit code',
              hintText: '000000',
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              textAlign: TextAlign.center,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) =>
                  value?.length == 6 ? null : 'Enter all 6 digits.',
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              AuthErrorText(message: _error!),
            ],
            if (_message != null) ...[
              const SizedBox(height: AppSpacing.md),
              Semantics(
                liveRegion: true,
                child: Text(
                  _message!,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.success),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              key: const Key('auth-code-verify'),
              onPressed: _busy ? null : _verify,
              child: _busy
                  ? const AuthButtonProgress()
                  : Text(isConfirmation ? 'Confirm email' : 'Verify code'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              key: const Key('auth-code-resend'),
              onPressed: _busy ? null : _resend,
              child: const Text('Resend code'),
            ),
            TextButton(
              key: const Key('auth-code-change-email'),
              onPressed: _busy
                  ? null
                  : () => context.go(
                      authLocation(
                        isConfirmation
                            ? '/auth/sign-up'
                            : '/auth/forgot-password',
                        {'email': widget.email},
                      ),
                    ),
              child: const Text('Use a different email'),
            ),
            if (isConfirmation)
              TextButton(
                key: const Key('auth-code-back-to-signin'),
                onPressed: _busy ? null : () => context.go('/auth/sign-in'),
                child: const Text('Back to sign in'),
              ),
          ],
        ),
      ),
    );
  }
}
