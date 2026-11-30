import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';

/// Whether the first-launch introduction has been completed.
class OnboardingController extends Notifier<bool> {
  @override
  bool build() => ref.watch(appPreferencesProvider).onboardingSeen;

  /// Persists completion so the introduction never shows again.
  Future<void> complete() async {
    await ref.read(appPreferencesProvider).setOnboardingSeen();
    state = true;
  }
}

final onboardingSeenProvider = NotifierProvider<OnboardingController, bool>(
  OnboardingController.new,
);
