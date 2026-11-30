import 'package:safe_device/safe_device.dart';

/// Snapshot of the device's security posture.
class DeviceSecurityReport {
  const DeviceSecurityReport({
    required this.isRooted,
    required this.isEmulator,
    required this.isDeveloperMode,
  });

  final bool isRooted;
  final bool isEmulator;
  final bool isDeveloperMode;

  /// Whether the device is rooted or emulated.
  bool get isCompromised => isRooted || isEmulator;
}

/// Reads root, emulator and developer-mode status from the platform.
class DeviceSecurityService {
  /// Runs all checks; a failed check is reported as not detected.
  Future<DeviceSecurityReport> check() async {
    final results = await Future.wait([
      _safe(() => SafeDevice.isJailBroken),
      _safe(() async => !await SafeDevice.isRealDevice),
      _safe(() => SafeDevice.isDevelopmentModeEnable),
    ]);
    return DeviceSecurityReport(
      isRooted: results[0],
      isEmulator: results[1],
      isDeveloperMode: results[2],
    );
  }

  Future<bool> _safe(Future<bool> Function() check) async {
    try {
      return await check();
    } on Object {
      return false;
    }
  }
}
