import 'package:dio/dio.dart';

import '../../../core/network/error_mapper.dart';
import '../../../core/network/request_flags.dart';
import '../../../shared/models/token_pair.dart';
import '../../../shared/models/user.dart';

/// Server timing for a freshly issued one-time code.
class OtpTicket {
  const OtpTicket({required this.expiresIn, required this.resendAfter});

  /// Parses `expires_in` and `resend_after`, defaulting to server limits.
  factory OtpTicket.fromJson(Map<String, dynamic>? json) => OtpTicket(
    expiresIn: Duration(seconds: (json?['expires_in'] as num?)?.toInt() ?? 300),
    resendAfter: Duration(
      seconds: (json?['resend_after'] as num?)?.toInt() ?? 60,
    ),
  );

  final Duration expiresIn;
  final Duration resendAfter;
}

/// Raw calls to the authentication and profile endpoints.
class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  /// Signs in with email and password.
  Future<({TokenPair tokens, User user})> login(
    String email,
    String password,
  ) => _call(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'email': email, 'password': password},
      options: RequestFlags.public,
    );
    final data = res.data!;
    return (
      tokens: TokenPair.fromJson(data),
      user: User.fromJson(data['user'] as Map<String, dynamic>),
    );
  });

  /// Creates an unverified account; the server emails a verification code.
  Future<void> register({
    required String email,
    required String username,
    required String password,
    String? displayName,
  }) => _call(
    () => _dio.post<dynamic>(
      '/auth/register',
      data: {
        'email': email,
        'username': username,
        'password': password,
        if (displayName != null && displayName.isNotEmpty)
          'display_name': displayName,
      },
      options: RequestFlags.public,
    ),
  );

  /// Sends a new account verification code to [email].
  Future<OtpTicket> requestOtp(String email) => _call(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/otp/request',
      data: {'email': email},
      options: RequestFlags.public,
    );
    return OtpTicket.fromJson(res.data);
  });

  /// Verifies the account; returns tokens only if the server issues them.
  Future<TokenPair?> verifyOtp(String email, String code) => _call(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/otp/verify',
      data: {'email': email, 'code': code},
      options: RequestFlags.public,
    );
    final data = res.data;
    return (data != null &&
            data['access'] is String &&
            data['refresh'] is String)
        ? TokenPair.fromJson(data)
        : null;
  });

  /// Sends a password reset code to [email].
  Future<OtpTicket> requestPasswordReset(String email) => _call(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/auth/password/reset/request',
      data: {'email': email},
      options: RequestFlags.public,
    );
    return OtpTicket.fromJson(res.data);
  });

  /// Sets a new password using the emailed reset [code].
  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) => _call(
    () => _dio.post<dynamic>(
      '/auth/password/reset/confirm',
      data: {'email': email, 'code': code, 'new_password': newPassword},
      options: RequestFlags.public,
    ),
  );

  /// Revokes the current access token and the given [refresh] token.
  Future<void> logout(String refresh) => _call(
    () => _dio.post<dynamic>('/auth/logout', data: {'refresh': refresh}),
  );

  /// Fetches the signed-in user's profile.
  Future<User> me() => _call(() async {
    final res = await _dio.get<Map<String, dynamic>>('/users/me');
    return User.fromJson(res.data!);
  });

  Future<T> _call<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on Object catch (e) {
      throw ErrorMapper.map(e);
    }
  }
}
