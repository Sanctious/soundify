import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/digits.dart';
import '../../../../core/utils/validators.dart';

/// Six-digit code input that accepts Persian digits and reports completion.
///
/// Focuses itself once the route transition ends, so a route being replaced
/// underneath cannot dismiss the keyboard.
class OtpField extends StatefulWidget {
  const OtpField({super.key, required this.controller, this.onCompleted});

  final TextEditingController controller;
  final ValueChanged<String>? onCompleted;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  final _focus = FocusNode();
  Animation<double>? _routeAnimation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeAnimation != null) return;
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.isCompleted) {
      _focusAfterFrame();
    } else {
      _routeAnimation = animation..addStatusListener(_onRouteStatus);
    }
  }

  void _onRouteStatus(AnimationStatus status) {
    if (!status.isCompleted) return;
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _focusAfterFrame();
  }

  void _focusAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        controller: widget.controller,
        focusNode: _focus,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
        autofillHints: const [AutofillHints.oneTimeCode],
        validator: Validators.otp,
        inputFormatters: [
          _DigitsFormatter(),
          LengthLimitingTextInputFormatter(6),
        ],
        style: const TextStyle(
          fontFamily: AppTheme.monoFontFamily,
          fontSize: 28,
          letterSpacing: 12,
        ),
        decoration: const InputDecoration(
          hintText: '------',
          counterText: '',
          errorStyle: TextStyle(fontSize: 0, height: 0),
        ),
        onChanged: (value) {
          if (value.length == 6) widget.onCompleted?.call(value);
        },
      ),
    );
  }
}

class _DigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = normalizeDigits(newValue.text).replaceAll(RegExp(r'\D'), '');
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}
