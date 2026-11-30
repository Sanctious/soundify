import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/security/biometric_service.dart';
import '../../../shared/models/user.dart';
import '../data/auth_providers.dart';

/// Lifecycle stage of the user session.
enum SessionStatus { unknown, unauthenticated, locked, authenticated }

/// Current session status, signed-in user and expiry flag.
class SessionState {
  const SessionState(this.status, {this.user, this.expired = false});

  final SessionStatus status;
  final User? user;
  final bool expired;
}

/// Owns the session lifecycle: startup restore, sign-in, biometric unlock and sign-out.
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    final sub = ref.watch(sessionExpiredProvider).stream.listen((_) {
      state = const SessionState(SessionStatus.unauthenticated, expired: true);
    });
    ref.onDispose(sub.cancel);
    return const SessionState(SessionStatus.unknown);
  }

  /// Restores the stored session, locking it when biometric login is enabled.
  Future<void> restore() async {
    final hasSession = await ref.read(authRepositoryProvider).hasSession();
    final biometric = ref.read(appPreferencesProvider).biometricEnabled;
    state = SessionState(
      !hasSession
          ? SessionStatus.unauthenticated
          : biometric
          ? SessionStatus.locked
          : SessionStatus.authenticated,
    );
  }

  /// Marks the session active after a successful sign-in.
  void signedIn(User user) {
    state = SessionState(SessionStatus.authenticated, user: user);
  }

  /// Prompts for biometrics and unlocks the stored session on success.
  Future<BiometricResult> unlock() async {
    final result = await ref
        .read(biometricServiceProvider)
        .authenticate('برای ورود به Soundify هویت خود را تأیید کنید');
    if (result == BiometricResult.success) {
      state = const SessionState(SessionStatus.authenticated);
    }
    return result;
  }

  /// Signs out, revoking tokens and disabling biometric login.
  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    await ref.read(appPreferencesProvider).setBiometricEnabled(false);
    ref.invalidate(biometricEnabledProvider);
    state = const SessionState(SessionStatus.unauthenticated);
  }
}

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

final currentUserProvider = FutureProvider<User>((ref) async {
  final session = ref.watch(sessionControllerProvider);
  if (session.status != SessionStatus.authenticated) {
    throw StateError('No active session');
  }
  return ref.watch(authRepositoryProvider).me();
});

/// Whether biometric login is enabled, persisted in preferences.
class BiometricEnabledController extends Notifier<bool> {
  @override
  bool build() => ref.watch(appPreferencesProvider).biometricEnabled;

  /// Enables biometric login after a confirming prompt; returns the prompt result.
  Future<BiometricResult> enable() async {
    final result = await ref
        .read(biometricServiceProvider)
        .authenticate('برای فعال‌سازی ورود با اثر انگشت تأیید کنید');
    if (result == BiometricResult.success) {
      await ref.read(appPreferencesProvider).setBiometricEnabled(true);
      state = true;
    }
    return result;
  }

  /// Disables biometric login.
  Future<void> disable() async {
    await ref.read(appPreferencesProvider).setBiometricEnabled(false);
    state = false;
  }
}

final biometricEnabledProvider =
    NotifierProvider<BiometricEnabledController, bool>(
      BiometricEnabledController.new,
    );
