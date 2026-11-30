import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_icons.dart';
import '../../auth/presentation/session_controller.dart';

/// Launch screen showing the logo while the stored session is restored.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) await ref.read(sessionControllerProvider.notifier).restore();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AppIcons.waveformFill,
              size: 88,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(AppConfig.appName, style: theme.textTheme.headlineMedium),
          ],
        ),
      ),
    );
  }
}
