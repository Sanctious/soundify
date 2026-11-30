import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Rectangular on/off switch with a sliding square thumb.
///
/// Disabled when [onChanged] is null.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  static const double _width = 40;
  static const double _height = 24;
  static const double _thumb = 16;
  static const double _inset = 3;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      child: GestureDetector(
        onTap: enabled ? () => onChanged!(!value) : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            width: _width,
            height: _height,
            decoration: BoxDecoration(
              color: value ? AppColors.primary : AppColors.muted,
              borderRadius: AppTheme.borderRadius,
              border: Border.all(
                color: value ? AppColors.primary : AppColors.border,
              ),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeOutCubic,
              alignment: value
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _inset - 1),
                child: Container(
                  width: _thumb,
                  height: _thumb,
                  decoration: BoxDecoration(
                    color: value
                        ? AppColors.primaryForeground
                        : AppColors.mutedForeground,
                    borderRadius: BorderRadius.circular(AppTheme.radius - 2),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
