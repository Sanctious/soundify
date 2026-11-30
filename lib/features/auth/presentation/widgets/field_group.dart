import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Joins related text fields into one bordered card separated by dividers.
///
/// Fields report validation errors through [FieldGroupScope], which turns the
/// border red; focus only strengthens the border color.
class FieldGroup extends StatefulWidget {
  const FieldGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  State<FieldGroup> createState() => _FieldGroupState();
}

class _FieldGroupState extends State<FieldGroup> {
  final Map<Object, String?> _errors = {};
  bool _focused = false;

  void _report(Object field, String? error) {
    if (_errors.containsKey(field) && _errors[field] == error) return;
    void apply() {
      if (mounted) setState(() => _errors[field] = error);
    }

    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => apply());
    } else {
      apply();
    }
  }

  void _remove(Object field) {
    if (_errors.remove(field) != null && mounted) setState(() {});
  }

  ThemeData _innerTheme(ThemeData theme) => theme.copyWith(
    inputDecorationTheme: theme.inputDecorationTheme.copyWith(
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      errorBorder: InputBorder.none,
      focusedErrorBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final hasError = _errors.values.any((e) => e != null);
    final borderColor = hasError
        ? AppColors.danger.withValues(alpha: 0.6)
        : (_focused ? AppColors.borderStrong : AppColors.border);

    final rows = <Widget>[];
    for (var i = 0; i < widget.children.length; i++) {
      if (i > 0) rows.add(const Divider(color: AppColors.border));
      rows.add(widget.children[i]);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (f) => setState(() => _focused = f),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppTheme.borderRadius,
            border: Border.all(color: borderColor),
          ),
          child: Theme(
            data: _innerTheme(Theme.of(context)),
            child: FieldGroupScope(
              report: _report,
              remove: _remove,
              child: Column(mainAxisSize: MainAxisSize.min, children: rows),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets fields inside a [FieldGroup] report their current validation error.
class FieldGroupScope extends InheritedWidget {
  const FieldGroupScope({
    super.key,
    required this.report,
    required this.remove,
    required super.child,
  });

  final void Function(Object field, String? error) report;
  final void Function(Object field) remove;

  /// Returns the enclosing scope, or null when the field stands alone.
  static FieldGroupScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FieldGroupScope>();

  @override
  bool updateShouldNotify(FieldGroupScope oldWidget) => false;
}
