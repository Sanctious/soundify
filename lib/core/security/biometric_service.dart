import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

/// Outcome of a biometric prompt.
enum BiometricResult {
  success,
  cancelled,
  unavailable,
  notEnrolled,
  lockedOut,
  failed,
}

/// Thin wrapper over [LocalAuthentication] with app-specific result mapping.
class BiometricService {
  BiometricService([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// Whether the device has biometric hardware with at least one enrolled credential.
  Future<bool> isAvailable() async {
    try {
      if (!await _auth.isDeviceSupported()) return false;
      if (!await _auth.canCheckBiometrics) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } on PlatformException {
      return false;
    } on LocalAuthException {
      return false;
    }
  }

  /// Shows the system biometric prompt with [reason].
  Future<BiometricResult> authenticate(String reason) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
        authMessages: const [
          AndroidAuthMessages(
            signInTitle: 'تأیید هویت',
            signInHint: 'انگشت خود را روی حسگر قرار دهید',
            cancelButton: 'انصراف',
          ),
        ],
      );
      return ok ? BiometricResult.success : BiometricResult.failed;
    } on LocalAuthException catch (e) {
      return switch (e.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.userRequestedFallback ||
        LocalAuthExceptionCode.timeout => BiometricResult.cancelled,
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noCredentialsSet => BiometricResult.notEnrolled,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => BiometricResult.lockedOut,
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable ||
        LocalAuthExceptionCode.uiUnavailable => BiometricResult.unavailable,
        _ => BiometricResult.failed,
      };
    } on PlatformException {
      return BiometricResult.failed;
    }
  }

  /// Persian message describing a non-success [result].
  static String messageFor(BiometricResult result) => switch (result) {
    BiometricResult.success => '',
    BiometricResult.cancelled => 'تأیید هویت لغو شد.',
    BiometricResult.unavailable => 'حسگر بیومتریک در دسترس نیست.',
    BiometricResult.notEnrolled =>
      'هیچ اثر انگشت یا چهره‌ای روی دستگاه ثبت نشده است.',
    BiometricResult.lockedOut =>
      'به دلیل تلاش‌های ناموفق، حسگر موقتاً قفل شده است.',
    BiometricResult.failed => 'تأیید هویت ناموفق بود.',
  };
}
