import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/utils/digits.dart';
import 'package:soundify/core/utils/validators.dart';

void main() {
  test('email', () {
    expect(Validators.email('a@b.co'), isNull);
    expect(Validators.email(' a@b.co '), isNull);
    expect(Validators.email('a@b'), isNotNull);
    expect(Validators.email(''), isNotNull);
  });

  test('new password needs 8+ chars with letters and digits', () {
    expect(Validators.newPassword('abc12345'), isNull);
    expect(Validators.newPassword('abc1234'), isNotNull);
    expect(Validators.newPassword('abcdefgh'), isNotNull);
    expect(Validators.newPassword('12345678'), isNotNull);
  });

  test('username', () {
    expect(Validators.username('student_01'), isNull);
    expect(Validators.username('ab'), isNotNull);
    expect(Validators.username('علی'), isNotNull);
  });

  test('otp requires six digits', () {
    expect(Validators.otp('123456'), isNull);
    expect(Validators.otp('12345'), isNotNull);
  });

  test('digit normalization', () {
    expect(normalizeDigits('۱۲۳٤٥6'), '123456');
    expect(toPersianDigits('0:45'), '۰:۴۵');
  });
}
