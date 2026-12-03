import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/providers.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/form_feedback.dart';
import '../../../shared/widgets/form/app_text_field.dart';
import '../../../shared/widgets/form/field_group.dart';
import '../data/auth_providers.dart';
import 'otp_screen.dart';
import 'session_controller.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/loading_button.dart';

/// Email and password sign-in screen.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(sessionControllerProvider).expired) {
        AppSnackbar.info(context, 'نشست شما منقضی شد. دوباره وارد شوید.');
      }
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateForm(context, _formKey)) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final repo = ref.read(authRepositoryProvider);
    try {
      final user = await repo.login(_email.text, _password.text);
      ref.read(sessionControllerProvider.notifier).signedIn(user);
    } on AppException catch (e) {
      if (!mounted) return;
      if (e.code == 'account_not_verified') {
        await _openVerification();
      } else {
        AppSnackbar.error(context, e);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openVerification() async {
    final repo = ref.read(authRepositoryProvider);
    var cooldown = const Duration(seconds: 60);
    try {
      cooldown = (await repo.requestOtp(_email.text)).resendAfter;
    } on AppException catch (e) {
      if (e.type != AppExceptionType.rateLimited && mounted) {
        AppSnackbar.error(context, e);
        return;
      }
    }
    if (!mounted) return;
    AppSnackbar.info(context, 'حساب شما تأیید نشده است. کد تأیید ارسال شد.');
    await context.push(
      AppRoutes.otp,
      extra: OtpArgs(
        email: _email.text.trim(),
        password: _password.text,
        cooldown: cooldown,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final security = ref.watch(deviceSecurityProvider).value;
    return AuthScaffold(
      logo: const AppLogo(size: 48),
      title: 'ورود به Soundify',
      subtitle: 'برای شنیدن موسیقی وارد حساب کاربری خود شوید',
      showBack: false,
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (security?.isCompromised ?? false) const _SecurityWarning(),
              FieldGroup(
                children: [
                  AppTextField(
                    controller: _email,
                    label: 'ایمیل',
                    icon: AppIcons.envelopeSimple,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    validator: Validators.email,
                  ),
                  AppTextField(
                    controller: _password,
                    label: 'رمز عبور',
                    icon: AppIcons.lockSimple,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    validator: Validators.requiredPassword,
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => context.push(
                    AppRoutes.forgotPassword,
                    extra: _email.text.trim(),
                  ),
                  child: const Text('رمز عبور را فراموش کرده‌اید؟'),
                ),
              ),
              const SizedBox(height: 8),
              LoadingButton(
                label: 'ورود',
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('حساب ندارید؟'),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.register),
                    child: const Text('ثبت‌نام کنید'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecurityWarning extends StatelessWidget {
  const _SecurityWarning();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: AppTheme.borderRadius,
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.5)),
      ),
      child: const Row(
        children: [
          Icon(AppIcons.shieldWarningFill, color: AppColors.danger),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'این دستگاه روت شده یا شبیه‌ساز است. امنیت حساب شما ممکن است در خطر باشد.',
            ),
          ),
        ],
      ),
    );
  }
}
