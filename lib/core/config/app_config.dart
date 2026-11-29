/// Static configuration values shared across the app.
abstract final class AppConfig {
  static const String appName = 'Soundify';
  static const String baseUrl = 'https://soundify.easyfound.ir/api/v1';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration searchDebounce = Duration(milliseconds: 400);
  static const Duration otpResendCooldown = Duration(seconds: 120);
}
