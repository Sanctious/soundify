import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'network/dio_client.dart';
import 'security/biometric_service.dart';
import 'security/device_security_service.dart';
import 'storage/app_preferences.dart';
import 'storage/token_storage.dart';

final appPreferencesProvider = Provider<AppPreferences>(
  (ref) => throw UnimplementedError('appPreferencesProvider not overridden'),
);

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final sessionExpiredProvider = Provider<StreamController<void>>((ref) {
  final controller = StreamController<void>.broadcast();
  ref.onDispose(controller.close);
  return controller;
});

final dioProvider = Provider<Dio>((ref) {
  final expired = ref.watch(sessionExpiredProvider);
  final dio = DioClient.createAuthenticated(
    storage: ref.watch(tokenStorageProvider),
    onSessionExpired: () => expired.add(null),
  );
  ref.onDispose(dio.close);
  return dio;
});

final biometricServiceProvider = Provider<BiometricService>(
  (ref) => BiometricService(),
);

final biometricAvailableProvider = FutureProvider<bool>(
  (ref) => ref.watch(biometricServiceProvider).isAvailable(),
);

final deviceSecurityProvider = FutureProvider<DeviceSecurityReport>(
  (ref) => DeviceSecurityService().check(),
);
