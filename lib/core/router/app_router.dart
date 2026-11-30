import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/session_controller.dart';
import '../../features/auth/presentation/unlock_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/onboarding/presentation/onboarding_controller.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionControllerProvider, (_, _) => refresh.value++);
  ref.listen(onboardingSeenProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => resolveRedirect(
      status: ref.read(sessionControllerProvider).status,
      onboardingSeen: ref.read(onboardingSeenProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) =>
            LoginScreen(initialEmail: state.extra as String?),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.otp,
        redirect: (context, state) =>
            state.extra is OtpArgs ? null : AppRoutes.login,
        builder: (context, state) => OtpScreen(args: state.extra! as OtpArgs),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) =>
            ForgotPasswordScreen(initialEmail: state.extra as String?),
      ),
      GoRoute(
        path: AppRoutes.unlock,
        builder: (context, state) => const UnlockScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

/// Decides where [location] should redirect for the given session state.
@visibleForTesting
String? resolveRedirect({
  required SessionStatus status,
  required bool onboardingSeen,
  required String location,
}) {
  String? goTo(String target) => location == target ? null : target;

  if (status == SessionStatus.unknown) return goTo(AppRoutes.splash);
  if (!onboardingSeen) return goTo(AppRoutes.onboarding);

  switch (status) {
    case SessionStatus.unknown:
    case SessionStatus.unauthenticated:
      return AppRoutes.guestOnly.contains(location) ? null : AppRoutes.login;
    case SessionStatus.locked:
      return goTo(AppRoutes.unlock);
    case SessionStatus.authenticated:
      final isEntry =
          AppRoutes.guestOnly.contains(location) ||
          location == AppRoutes.splash ||
          location == AppRoutes.onboarding ||
          location == AppRoutes.unlock;
      return isEntry ? AppRoutes.home : null;
  }
}
