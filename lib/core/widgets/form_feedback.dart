import 'package:flutter/material.dart';

import 'app_snackbar.dart';

/// Validates [formKey] and shows the first invalid field's message as a toast.
///
/// Returns true when every field is valid.
bool validateForm(BuildContext context, GlobalKey<FormState> formKey) {
  final invalid = formKey.currentState!.validateGranularly();
  if (invalid.isEmpty) return true;
  final message = invalid.first.errorText;
  if (message != null) AppSnackbar.error(context, message);
  return false;
}
