import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import 'field_group.dart';

/// Text form field for auth forms; Latin inputs are laid out left-to-right.
///
/// Errors never render inline: the placeholder and icon turn red and the
/// enclosing [FieldGroup] is notified. For [obscure] fields the visibility
/// toggle appears once text is entered.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.obscure = false,
    this.ltr = true,
    this.enabled = true,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final bool obscure;
  final bool ltr;
  final bool enabled;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  final _fieldKey = GlobalKey<FormFieldState<String>>();
  late bool _hidden = widget.obscure;
  FieldGroupScope? _group;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _group = FieldGroupScope.maybeOf(context);
  }

  @override
  void dispose() {
    _group?.remove(this);
    super.dispose();
  }

  String? _validate(String? value) {
    final error = widget.validator?.call(widget.controller.text);
    _group?.report(this, error);
    return error;
  }

  void _onChanged(FormFieldState<String> field, String value) {
    field.didChange(value);
    if (field.hasError) field.validate();
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: _fieldKey,
      initialValue: widget.controller.text,
      validator: _validate,
      builder: (field) {
        final hasError = field.hasError;
        final errorColor = hasError ? AppColors.danger : null;
        final input = TextField(
          controller: widget.controller,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          obscureText: _hidden,
          enabled: widget.enabled,
          autocorrect: false,
          enableSuggestions: !widget.obscure,
          textDirection: widget.ltr ? TextDirection.ltr : null,
          onChanged: (v) => _onChanged(field, v),
          onSubmitted: widget.onSubmitted,
          decoration: InputDecoration(
            hintText: widget.label,
            hintTextDirection: Directionality.of(context),
            hintStyle: TextStyle(color: errorColor),
            prefixIcon: Icon(widget.icon, size: 20, color: errorColor),
            suffixIcon: widget.obscure && widget.controller.text.isNotEmpty
                ? IconButton(
                    tooltip: _hidden ? 'نمایش رمز' : 'پنهان کردن رمز',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      _hidden ? AppIcons.eyeSlash : AppIcons.eye,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null,
          ),
        );
        return input;
      },
    );
  }
}
