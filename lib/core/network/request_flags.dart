import 'package:dio/dio.dart';

/// Keys stored in [RequestOptions.extra] to steer interceptor behavior.
abstract final class RequestFlags {
  static const String skipAuth = 'skip_auth';
  static const String retried = 'auth_retried';

  /// Options for endpoints that must be sent without a bearer token.
  static Options get public => Options(extra: {skipAuth: true});
}
