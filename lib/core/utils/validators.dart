/// Form field validators returning a Persian error message or null.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final RegExp _username = RegExp(r'^[a-zA-Z0-9_.]{3,30}$');
  static final RegExp _letter = RegExp('[a-zA-Z]');
  static final RegExp _digit = RegExp(r'\d');

  /// Requires a syntactically valid email address.
  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'ایمیل را وارد کنید.';
    if (!_email.hasMatch(v)) return 'ایمیل معتبر نیست.';
    return null;
  }

  /// Requires a non-empty password, used on the login form.
  static String? requiredPassword(String? value) =>
      (value ?? '').isEmpty ? 'رمز عبور را وارد کنید.' : null;

  /// Requires at least 8 characters with both letters and digits.
  static String? newPassword(String? value) {
    final v = value ?? '';
    if (v.length < 8) return 'رمز عبور باید حداقل ۸ کاراکتر باشد.';
    if (!_letter.hasMatch(v) || !_digit.hasMatch(v)) {
      return 'رمز عبور باید شامل حروف انگلیسی و عدد باشد.';
    }
    return null;
  }

  /// Requires 3–30 Latin letters, digits, dot or underscore.
  static String? username(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'نام کاربری را وارد کنید.';
    if (!_username.hasMatch(v)) {
      return 'نام کاربری ۳ تا ۳۰ حرف انگلیسی، عدد، نقطه یا _ باشد.';
    }
    return null;
  }

  /// Requires exactly six digits.
  static String? otp(String? value) => RegExp(r'^\d{6}$').hasMatch(value ?? '')
      ? null
      : 'کد ۶ رقمی را وارد کنید.';

  /// Returns a validator that requires the value to equal [other].
  static String? Function(String?) matches(String Function() other) =>
      (value) => value == other() ? null : 'تکرار رمز عبور مطابقت ندارد.';
}
