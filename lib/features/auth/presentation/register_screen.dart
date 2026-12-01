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
import 'otp_screen.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/loading_button.dart';

/// New account form; continues to email verification on success.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_name, _username, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!validateForm(context, _formKey)) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .register(
            email: _email.text,
            username: _username.text,
            password: _password.text,
            displayName: _name.text,
          );
      if (!mounted) return;
      AppSnackbar.info(context, 'کد تأیید به ایمیل شما ارسال شد.');
      context.pushReplacement(
        AppRoutes.otp,
        extra: OtpArgs(email: _email.text.trim(), password: _password.text),
      );
    } on AppException catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      icon: AppIcons.userCircleFill,
      title: 'ساخت حساب کاربری',
      subtitle: 'چند قدم تا دنیای موسیقی فاصله دارید',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FieldGroup(
                children: [
                  AppTextField(
                    controller: _name,
                    label: 'نام نمایشی (اختیاری)',
                    icon: AppIcons.user,
                    ltr: false,
                    autofillHints: const [AutofillHints.name],
                  ),
                  AppTextField(
                    controller: _username,
                    label: 'نام کاربری',
                    icon: AppIcons.userCircle,
                    autofillHints: const [AutofillHints.newUsername],
                    validator: Validators.username,
                  ),
                  AppTextField(
                    controller: _email,
                    label: 'ایمیل',
                    icon: AppIcons.envelopeSimple,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    validator: Validators.email,
                  ),
                ],
              ),
              FieldGroup(
                children: [
                  AppTextField(
                    controller: _password,
                    label: 'رمز عبور',
                    icon: AppIcons.lockSimple,
                    obscure: true,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: Validators.newPassword,
                  ),
                  AppTextField(
                    controller: _confirm,
                    label: 'تکرار رمز عبور',
                    icon: AppIcons.lockKey,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    validator: Validators.matches(() => _password.text),
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LoadingButton(
                label: 'ثبت‌نام',
                loading: _loading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
