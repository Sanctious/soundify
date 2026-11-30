import '../../../core/storage/token_storage.dart';
import '../../../shared/models/user.dart';
import 'auth_api.dart';

/// Coordinates auth API calls with secure token persistence.
class AuthRepository {
  AuthRepository(this._api, this._tokens);

  final AuthApi _api;
  final TokenStorage _tokens;

  /// Whether a stored session exists.
  Future<bool> hasSession() async => await _tokens.read() != null;

  /// Signs in and stores the issued tokens.
  Future<User> login(String email, String password) async {
    final result = await _api.login(email.trim(), password);
    await _tokens.save(result.tokens);
    return result.user;
  }

  /// Registers a new account; verification is required before login.
  Future<void> register({
    required String email,
    required String username,
    required String password,
    String? displayName,
  }) => _api.register(
    email: email.trim(),
    username: username.trim(),
    password: password,
    displayName: displayName?.trim(),
  );

  /// Requests a new verification code.
  Future<OtpTicket> requestOtp(String email) => _api.requestOtp(email.trim());

  /// Verifies the account, then signs in when tokens or [password] are available.
  ///
  /// Returns the user when a session was established, otherwise null.
  Future<User?> verifyOtp({
    required String email,
    required String code,
    String? password,
  }) async {
    final tokens = await _api.verifyOtp(email.trim(), code);
    if (tokens != null) {
      await _tokens.save(tokens);
      return _api.me();
    }
    if (password != null) return login(email, password);
    return null;
  }

  /// Requests a password reset code.
  Future<OtpTicket> requestPasswordReset(String email) =>
      _api.requestPasswordReset(email.trim());

  /// Sets a new password with the reset code.
  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) => _api.confirmPasswordReset(
    email: email.trim(),
    code: code,
    newPassword: newPassword,
  );

  /// Fetches the current profile.
  Future<User> me() => _api.me();

  /// Updates the display name and/or avatar URL.
  Future<User> updateProfile({String? displayName, String? avatarUrl}) =>
      _api.updateProfile(
        displayName: displayName?.trim(),
        avatarUrl: avatarUrl?.trim(),
      );

  /// Revokes the session on the server when possible and clears local tokens.
  Future<void> logout() async {
    final tokens = await _tokens.read();
    if (tokens != null) {
      await _api.logout(tokens.refresh).catchError((Object _) {});
    }
    await _tokens.clear();
  }
}
