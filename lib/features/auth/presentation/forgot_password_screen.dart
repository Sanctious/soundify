import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/form_feedback.dart';
import '../../../shared/widgets/form/app_text_field.dart';
import '../../../shared/widgets/form/field_group.dart';
import '../data/auth_providers.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/loading_button.dart';
import 'widgets/otp_field.dart';
import 'widgets/resend_countdown.dart';

/// Two-step password reset: request a code, then set a new password with it.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  Duration? _cooldown;
  bool _loading = false;

  bool get _codeSent => _cooldown != null;

  @override
  void dispose() {
    for (final c in [_email, _code, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<Duration?> _requestCode() async {
    try {
      final ticket = await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(_email.text);
      if (mounted) {
        AppSnackbar.info(context, 'کد بازیابی به ایمیل شما ارسال شد.');
      }
      return ticket.resendAfter;
    } on AppException catch (e) {
      if (mounted) AppSnackbar.error(context, e);
      return e.type == AppExceptionType.rateLimited
          ? const Duration(seconds: 60)
          : null;
    }
  }

  Future<void> _sendCode() async {
    if (!validateForm(context, _emailForm)) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final cooldown = await _requestCode();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _cooldown = cooldown;
    });
  }

  Future<void> _confirmReset() async {
    if (!validateForm(context, _resetForm)) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .confirmPasswordReset(
            email: _email.text,
            code: _code.text,
            newPassword: _password.text,
          );
      if (!mounted) return;
      AppSnackbar.info(context, 'رمز عبور تغییر کرد. با رمز جدید وارد شوید.');
      context.go(AppRoutes.login, extra: _email.text.trim());
    } on AppException catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      icon: AppIcons.keyFill,
      title: _codeSent ? 'تعیین رمز جدید' : 'بازیابی رمز عبور',
      subtitle: _codeSent
          ? 'کد ارسال‌شده به ${_email.text.trim()} و رمز جدید را وارد کنید'
          : 'ایمیل حساب خود را وارد کنید تا کد بازیابی ارسال شود',
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _codeSent ? _buildResetStep() : _buildEmailStep(),
      ),
    );
  }

  Widget _buildEmailStep() {
    return Form(
      key: _emailForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldGroup(
            children: [
              AppTextField(
                controller: _email,
                label: 'ایمیل',
                icon: AppIcons.envelopeSimple,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
                onSubmitted: (_) => _sendCode(),
              ),
            ],
          ),
          LoadingButton(
            label: 'ارسال کد',
            loading: _loading,
            onPressed: _sendCode,
          ),
        ],
      ),
    );
  }

  Widget _buildResetStep() {
    return Form(
      key: _resetForm,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OtpField(controller: _code),
          FieldGroup(
            children: [
              AppTextField(
                controller: _password,
                label: 'رمز عبور جدید',
                icon: AppIcons.lockSimple,
                obscure: true,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.newPassword,
              ),
              AppTextField(
                controller: _confirm,
                label: 'تکرار رمز عبور جدید',
                icon: AppIcons.lockKey,
                obscure: true,
                textInputAction: TextInputAction.done,
                validator: Validators.matches(() => _password.text),
                onSubmitted: (_) => _confirmReset(),
              ),
            ],
          ),
          LoadingButton(
            label: 'ثبت رمز جدید',
            loading: _loading,
            onPressed: _confirmReset,
          ),
          const SizedBox(height: 16),
          ResendCountdown(cooldown: _cooldown!, onResend: _requestCode),
          TextButton(
            onPressed: () => setState(() => _cooldown = null),
            child: const Text('تغییر ایمیل'),
          ),
        ],
      ),
    );
  }
}
