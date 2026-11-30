import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/biometric_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/app_snackbar.dart';
import 'session_controller.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/loading_button.dart';

/// Biometric gate shown on launch when biometric login is enabled.
class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await ref.read(sessionControllerProvider.notifier).unlock();
    if (!mounted) return;
    setState(() => _busy = false);
    if (result != BiometricResult.success &&
        result != BiometricResult.cancelled) {
      AppSnackbar.error(context, BiometricService.messageFor(result));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      icon: AppIcons.fingerprint,
      title: 'ورود با اثر انگشت',
      subtitle: 'برای ادامه، هویت خود را با حسگر بیومتریک تأیید کنید',
      showBack: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoadingButton(
            label: 'تأیید هویت',
            loading: _busy,
            onPressed: _unlock,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _busy
                ? null
                : () => ref.read(sessionControllerProvider.notifier).logout(),
            child: const Text('ورود با ایمیل و رمز عبور'),
          ),
        ],
      ),
    );
  }
}
