/// Route paths of the app.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';
  static const String forgotPassword = '/forgot-password';
  static const String unlock = '/unlock';
  static const String home = '/home';
  static const String profile = '/profile';

  static const Set<String> guestOnly = {login, register, otp, forgotPassword};
}
