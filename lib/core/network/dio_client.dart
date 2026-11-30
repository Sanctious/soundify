import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

/// Factory for the configured [Dio] instances used by all API calls.
abstract final class DioClient {
  /// Creates a [Dio] with base URL, timeouts, JSON headers and debug logging.
  static Dio create({List<Interceptor> interceptors = const []}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        sendTimeout: AppConfig.connectTimeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: const {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.addAll(interceptors);
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          responseBody: false,
          requestHeader: false,
          logPrint: (line) => debugPrint(line.toString()),
        ),
      );
    }
    return dio;
  }

  /// Creates the API client with token injection and automatic refresh.
  static Dio createAuthenticated({
    required TokenStorage storage,
    required void Function() onSessionExpired,
  }) {
    final dio = create();
    dio.interceptors.insert(
      0,
      AuthInterceptor(
        dio: dio,
        refreshDio: create(),
        storage: storage,
        onSessionExpired: onSessionExpired,
      ),
    );
    return dio;
  }
}
