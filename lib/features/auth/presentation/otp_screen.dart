import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/form_feedback.dart';
import '../data/auth_providers.dart';
import 'session_controller.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/loading_button.dart';
import 'widgets/otp_field.dart';
import 'widgets/resend_countdown.dart';

/// Arguments for [OtpScreen]; [password] enables automatic sign-in after verification.
class OtpArgs {
  const OtpArgs({
    required this.email,
    this.password,
    this.cooldown = const Duration(seconds: 60),
  });

  final String email;
  final String? password;
  final Duration cooldown;
}

/// Email verification screen with a resend countdown.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.args});

  final OtpArgs args;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_loading || !validateForm(context, _formKey)) return;
    setState(() => _loading = true);
    try {
      final user = await ref
          .read(authRepositoryProvider)
          .verifyOtp(
            email: widget.args.email,
            code: _code.text,
            password: widget.args.password,
          );
      if (!mounted) return;
      if (user != null) {
        ref.read(sessionControllerProvider.notifier).signedIn(user);
      } else {
        AppSnackbar.info(context, 'حساب شما تأیید شد. اکنون وارد شوید.');
        context.go(AppRoutes.login, extra: widget.args.email);
      }
    } on AppException catch (e) {
      if (!mounted) return;
      _code.clear();
      AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<Duration?> _resend() async {
    try {
      final ticket = await ref
          .read(authRepositoryProvider)
          .requestOtp(widget.args.email);
      if (mounted) AppSnackbar.info(context, 'کد جدید ارسال شد.');
      return ticket.resendAfter;
    } on AppException catch (e) {
      if (mounted) AppSnackbar.error(context, e);
      return e.type == AppExceptionType.rateLimited
          ? const Duration(seconds: 60)
          : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      icon: AppIcons.envelopeSimpleFill,
      title: 'تأیید ایمیل',
      subtitle: 'کد ۶ رقمی ارسال‌شده به ${widget.args.email} را وارد کنید',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OtpField(controller: _code, onCompleted: (_) => _verify()),
            LoadingButton(
              label: 'تأیید',
              loading: _loading,
              onPressed: _verify,
            ),
            const SizedBox(height: 16),
            ResendCountdown(cooldown: widget.args.cooldown, onResend: _resend),
          ],
        ),
      ),
    );
  }
}
