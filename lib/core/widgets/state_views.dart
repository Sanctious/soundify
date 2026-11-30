import 'package:flutter/material.dart';

import '../errors/app_exception.dart';
import '../network/error_mapper.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';

/// Centered fixed-size spinner for a loading screen or section.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox.square(
      dimension: 28,
      child: CircularProgressIndicator(strokeWidth: 2.5),
    ),
  );
}

/// Placeholder shown when a list has no items; scrolls when space is short.
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.mutedForeground),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.titleMedium),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedForeground,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

/// Error placeholder with the Persian message and a retry button.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final e = ErrorMapper.map(error);
    final offline =
        e.type == AppExceptionType.network ||
        e.type == AppExceptionType.timeout;
    return EmptyView(
      icon: offline ? AppIcons.wifiSlash : AppIcons.warningCircle,
      title: offline ? 'اتصال برقرار نشد' : 'مشکلی پیش آمد',
      message: e.message,
      action: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(minimumSize: const Size(140, 44)),
        onPressed: onRetry,
        icon: const Icon(AppIcons.arrowClockwise, size: 18),
        label: const Text('تلاش مجدد'),
      ),
    );
  }
}
