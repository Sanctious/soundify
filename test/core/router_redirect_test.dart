import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/router/app_router.dart';
import 'package:soundify/core/router/app_routes.dart';
import 'package:soundify/features/auth/presentation/session_controller.dart';

String? go(SessionStatus status, String location, {bool onboarding = true}) =>
    resolveRedirect(
      status: status,
      onboardingSeen: onboarding,
      location: location,
    );

void main() {
  test('unknown session stays on splash', () {
    expect(go(SessionStatus.unknown, AppRoutes.splash), isNull);
    expect(go(SessionStatus.unknown, AppRoutes.home), AppRoutes.splash);
  });

  test('first launch shows onboarding before anything else', () {
    expect(
      go(SessionStatus.unauthenticated, AppRoutes.login, onboarding: false),
      AppRoutes.onboarding,
    );
  });

  test('guests may only open auth screens', () {
    expect(go(SessionStatus.unauthenticated, AppRoutes.register), isNull);
    expect(go(SessionStatus.unauthenticated, AppRoutes.otp), isNull);
    expect(go(SessionStatus.unauthenticated, AppRoutes.home), AppRoutes.login);
    expect(
      go(SessionStatus.unauthenticated, AppRoutes.splash),
      AppRoutes.login,
    );
  });

  test('locked session is held on the unlock screen', () {
    expect(go(SessionStatus.locked, AppRoutes.home), AppRoutes.unlock);
    expect(go(SessionStatus.locked, AppRoutes.unlock), isNull);
  });

  test('signed-in users skip entry screens', () {
    expect(go(SessionStatus.authenticated, AppRoutes.login), AppRoutes.home);
    expect(go(SessionStatus.authenticated, AppRoutes.unlock), AppRoutes.home);
    expect(go(SessionStatus.authenticated, AppRoutes.profile), isNull);
  });
}
