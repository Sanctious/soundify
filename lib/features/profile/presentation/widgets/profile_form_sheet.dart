import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/form_feedback.dart';
import '../../../../shared/models/user.dart';
import '../../../../shared/widgets/form/app_text_field.dart';
import '../../../../shared/widgets/form/field_group.dart';
import '../../../auth/data/auth_providers.dart';
import '../../../auth/presentation/session_controller.dart';
import '../../../auth/presentation/widgets/loading_button.dart';

/// Opens the profile editor for [user]'s display name and avatar URL.
Future<void> showProfileForm(BuildContext context, User user) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => _ProfileForm(user: user),
    );

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.user});

  final User user;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.displayName);
  late final _avatar = TextEditingController(text: widget.user.avatarUrl);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _avatar.dispose();
    super.dispose();
  }

  static String? _validateUrl(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final uri = Uri.tryParse(v);
    final ok =
        uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
    return ok ? null : 'آدرس تصویر باید با http یا https شروع شود.';
  }

  Future<void> _save() async {
    if (!validateForm(context, _formKey)) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .updateProfile(
            displayName: _name.text,
            avatarUrl:
                _avatar.text.trim().isEmpty && widget.user.avatarUrl == null
                ? null
                : _avatar.text,
          );
      ref.invalidate(currentUserProvider);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(AppSnackbar.build('پروفایل به‌روزرسانی شد.'));
    } on Object catch (e) {
      if (mounted) AppSnackbar.error(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'ویرایش پروفایل',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            FieldGroup(
              children: [
                AppTextField(
                  controller: _name,
                  label: 'نام نمایشی',
                  icon: AppIcons.user,
                  ltr: false,
                  autofillHints: const [AutofillHints.name],
                  validator: (v) => (v ?? '').trim().isEmpty
                      ? 'نام نمایشی را وارد کنید.'
                      : null,
                ),
                AppTextField(
                  controller: _avatar,
                  label: 'آدرس تصویر پروفایل (اختیاری)',
                  icon: AppIcons.userCircle,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  validator: _validateUrl,
                  onSubmitted: (_) => _save(),
                ),
              ],
            ),
            LoadingButton(
              label: 'ذخیره تغییرات',
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
