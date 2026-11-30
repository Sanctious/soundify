/// Category of a failure, used by the UI to pick visuals and retry behavior.
enum AppExceptionType {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
  rateLimited,
  server,
  cancelled,
  unknown,
}

/// Single error type surfaced from the data layer to the UI.
class AppException implements Exception {
  const AppException({
    required this.type,
    required this.message,
    this.code,
    this.statusCode,
    this.details = const {},
  });

  final AppExceptionType type;

  final String message;

  final String? code;
  final int? statusCode;
  final Map<String, dynamic> details;

  /// Whether retrying the same request may succeed.
  bool get isRetryable => switch (type) {
    AppExceptionType.network ||
    AppExceptionType.timeout ||
    AppExceptionType.server ||
    AppExceptionType.rateLimited => true,
    _ => false,
  };

  @override
  String toString() => 'AppException($type, $statusCode, $code): $message';
}
