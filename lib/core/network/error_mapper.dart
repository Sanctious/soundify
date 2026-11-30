import 'dart:io';

import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Converts transport and server errors into [AppException].
abstract final class ErrorMapper {
  static const Map<String, String> _codeMessages = {
    'invalid_credentials': 'ایمیل یا رمز عبور اشتباه است.',
    'invalid_email': 'ایمیل وارد شده معتبر نیست.',
    'weak_password': 'رمز عبور ضعیف است.',
    'missing_fields': 'لطفاً همه فیلدهای لازم را پر کنید.',
    'email_already_exists': 'این ایمیل قبلاً ثبت شده است.',
    'username_already_exists': 'این نام کاربری قبلاً گرفته شده است.',
    'account_not_verified': 'حساب شما هنوز تأیید نشده است.',
    'account_disabled': 'حساب کاربری شما غیرفعال شده است.',
    'user_not_found': 'حسابی با این ایمیل پیدا نشد.',
    'invalid_otp': 'کد تأیید نادرست است.',
    'otp_expired': 'کد تأیید منقضی شده است.',
    'otp_attempts_exceeded':
        'تعداد تلاش‌ها بیش از حد مجاز است. کد جدید بگیرید.',
    'authentication_required': 'لطفاً دوباره وارد حساب خود شوید.',
    'track_not_found': 'آهنگ مورد نظر پیدا نشد.',
    'already_favorited': 'این آهنگ قبلاً به علاقه‌مندی‌ها اضافه شده است.',
    'already_in_playlist': 'این آهنگ قبلاً در پلی‌لیست وجود دارد.',
  };

  static const Map<AppExceptionType, String> _typeMessages = {
    AppExceptionType.network: 'اتصال به اینترنت برقرار نیست.',
    AppExceptionType.timeout: 'پاسخی از سرور دریافت نشد. دوباره تلاش کنید.',
    AppExceptionType.unauthorized: 'لطفاً دوباره وارد حساب خود شوید.',
    AppExceptionType.forbidden: 'اجازه انجام این کار را ندارید.',
    AppExceptionType.notFound: 'مورد درخواستی پیدا نشد.',
    AppExceptionType.conflict: 'این مورد از قبل وجود دارد.',
    AppExceptionType.validation: 'اطلاعات وارد شده معتبر نیست.',
    AppExceptionType.rateLimited: 'درخواست‌ها زیاد است. کمی بعد تلاش کنید.',
    AppExceptionType.server: 'خطای سرور. کمی بعد دوباره تلاش کنید.',
    AppExceptionType.cancelled: 'درخواست لغو شد.',
    AppExceptionType.unknown: 'خطای ناشناخته‌ای رخ داد.',
  };

  /// Maps any thrown object to an [AppException].
  static AppException map(Object error) {
    if (error is AppException) return error;
    if (error is DioException) return _fromDio(error);
    return AppException(
      type: AppExceptionType.unknown,
      message: _typeMessages[AppExceptionType.unknown]!,
    );
  }

  static AppException _fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return _build(AppExceptionType.timeout);
      case DioExceptionType.connectionError:
        return _build(AppExceptionType.network);
      case DioExceptionType.cancel:
        return _build(AppExceptionType.cancelled);
      case DioExceptionType.badResponse:
        return _fromResponse(e.response);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return e.error is SocketException
            ? _build(AppExceptionType.network)
            : _build(AppExceptionType.unknown);
    }
  }

  static AppException _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    final body = response?.data;
    String? code;
    String? serverMessage;
    var details = const <String, dynamic>{};

    if (body is Map && body['error'] is Map) {
      final error = body['error'] as Map;
      code = error['code'] as String?;
      serverMessage = error['message'] as String?;
      if (error['details'] is Map) {
        details = Map<String, dynamic>.from(error['details'] as Map);
      }
    }

    final type = _typeForStatus(status);
    return AppException(
      type: type,
      message: _codeMessages[code] ?? serverMessage ?? _typeMessages[type]!,
      code: code,
      statusCode: status,
      details: details,
    );
  }

  static AppExceptionType _typeForStatus(int? status) => switch (status) {
    400 || 422 => AppExceptionType.validation,
    401 => AppExceptionType.unauthorized,
    403 => AppExceptionType.forbidden,
    404 => AppExceptionType.notFound,
    409 => AppExceptionType.conflict,
    429 => AppExceptionType.rateLimited,
    final s? when s >= 500 => AppExceptionType.server,
    _ => AppExceptionType.unknown,
  };

  static AppException _build(AppExceptionType type) =>
      AppException(type: type, message: _typeMessages[type]!);
}
