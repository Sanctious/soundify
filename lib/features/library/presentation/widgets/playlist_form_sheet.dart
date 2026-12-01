import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/form_feedback.dart';
import '../../../../shared/models/playlist.dart';
import '../../../../shared/widgets/form/app_text_field.dart';
import '../../../../shared/widgets/form/field_group.dart';
import '../../../auth/presentation/widgets/loading_button.dart';
import '../library_providers.dart';

/// Opens the create form, or the edit form when [existing] is given.
///
/// Resolves to the created playlist, or null when editing or cancelled.
Future<Playlist?> showPlaylistForm(BuildContext context, {Playlist? existing}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<Playlist>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (_) => _PlaylistForm(existing: existing),
  );
}

class _PlaylistForm extends ConsumerStatefulWidget {
  const _PlaylistForm({this.existing});

  final Playlist? existing;

  @override
  ConsumerState<_PlaylistForm> createState() => _PlaylistFormState();
}

class _PlaylistFormState extends ConsumerState<_PlaylistForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _description = TextEditingController(
    text: widget.existing?.description,
  );
  bool _saving = false;

  bool get _editing => widget.existing != null;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!validateForm(context, _formKey)) return;
    setState(() => _saving = true);
    final controller = ref.read(playlistsProvider.notifier);
    try {
      Playlist? created;
      if (_editing) {
        await controller.edit(
          widget.existing!.id,
          name: _name.text,
          description: _description.text,
        );
      } else {
        created = await controller.create(
          name: _name.text,
          description: _description.text,
        );
      }
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context, created);
      messenger.showSnackBar(
        AppSnackbar.build(
          _editing ? 'پلی‌لیست ویرایش شد.' : 'پلی‌لیست ساخته شد.',
        ),
      );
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
              _editing ? 'ویرایش پلی‌لیست' : 'پلی‌لیست جدید',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            FieldGroup(
              children: [
                AppTextField(
                  controller: _name,
                  label: 'نام پلی‌لیست',
                  icon: AppIcons.playlist,
                  ltr: false,
                  validator: (v) => (v ?? '').trim().isEmpty
                      ? 'نام پلی‌لیست را وارد کنید.'
                      : null,
                ),
                AppTextField(
                  controller: _description,
                  label: 'توضیحات (اختیاری)',
                  icon: AppIcons.pencilSimple,
                  ltr: false,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _save(),
                ),
              ],
            ),
            LoadingButton(
              label: _editing ? 'ذخیره تغییرات' : 'ساخت پلی‌لیست',
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
