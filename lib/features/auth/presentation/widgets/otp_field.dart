import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/digits.dart';
import '../../../../core/utils/validators.dart';

/// Six-digit code input that accepts Persian digits and reports completion.
class OtpField extends StatelessWidget {
  const OtpField({super.key, required this.controller, this.onCompleted});

  final TextEditingController controller;
  final ValueChanged<String>? onCompleted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        controller: controller,
        autofocus: true,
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
          if (value.length == 6) onCompleted?.call(value);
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
