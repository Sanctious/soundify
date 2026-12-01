import 'package:flutter/material.dart';

import '../errors/app_exception.dart';
import '../network/error_mapper.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';

/// Shows short feedback messages at the bottom of the screen.
abstract final class AppSnackbar {
  /// Shows [error] as a Persian message; strings are shown as given.
  static void error(BuildContext context, Object error) {
    final message = switch (error) {
      final String text => text,
      final AppException e => e.message,
      _ => ErrorMapper.map(error).message,
    };
    _show(context, message, AppIcons.warningCircleFill, AppColors.danger);
  }

  /// Shows a neutral or success [message].
  static void info(BuildContext context, String message) =>
      _show(context, message, AppIcons.checkFill, AppColors.primary);

  static void _show(
    BuildContext context,
    String message,
    IconData icon,
    Color color,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(build(message, icon: icon, color: color));
  }

  /// Builds a styled snackbar for callers that hold a [ScaffoldMessengerState].
  static SnackBar build(
    String message, {
    IconData icon = AppIcons.checkFill,
    Color color = AppColors.primary,
  }) => SnackBar(
    content: Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(message)),
      ],
    ),
  );
}
