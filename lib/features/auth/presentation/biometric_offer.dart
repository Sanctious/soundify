import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/app_snackbar.dart';
import 'session_controller.dart';

/// Offers biometric login once per install when the device supports it.
Future<void> maybeOfferBiometric(BuildContext context, WidgetRef ref) async {
  final prefs = ref.read(appPreferencesProvider);
  if (prefs.biometricOffered || ref.read(biometricEnabledProvider)) return;
  if (!await ref.read(biometricAvailableProvider.future)) return;
  await prefs.setBiometricOffered();
  if (!context.mounted) return;

  final accepted = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(AppIcons.fingerprint, size: 40),
      title: const Text('ورود سریع با اثر انگشت'),
      content: const Text(
        'می‌خواهید دفعه بعد با اثر انگشت یا چهره وارد Soundify شوید؟',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('بعداً'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('فعال‌سازی'),
        ),
      ],
    ),
  );
  if (accepted != true) return;

  final result = await ref.read(biometricEnabledProvider.notifier).enable();
  if (!context.mounted) return;
  if (result == BiometricResult.success) {
    AppSnackbar.info(context, 'ورود با اثر انگشت فعال شد.');
  } else if (result != BiometricResult.cancelled) {
    AppSnackbar.error(context, BiometricService.messageFor(result));
  }
}
