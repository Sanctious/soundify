import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/errors/app_exception.dart';
import 'package:soundify/core/network/error_mapper.dart';

DioException _response(int status, Map<String, dynamic> body) {
  final options = RequestOptions(path: '/x');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: status, data: body),
  );
}

void main() {
  test('known server code maps to Persian message', () {
    final e = ErrorMapper.map(
      _response(400, {
        'error': {'code': 'invalid_credentials', 'message': 'x', 'details': {}},
      }),
    );
    expect(e.type, AppExceptionType.validation);
    expect(e.code, 'invalid_credentials');
    expect(e.message, 'ایمیل یا رمز عبور اشتباه است.');
    expect(e.isRetryable, isFalse);
  });

  test('unknown code falls back to server message', () {
    final e = ErrorMapper.map(
      _response(409, {
        'error': {'code': 'new_code', 'message': 'Server says', 'details': {}},
      }),
    );
    expect(e.type, AppExceptionType.conflict);
    expect(e.message, 'Server says');
  });

  test('connection error is retryable network failure', () {
    final e = ErrorMapper.map(
      DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.connectionError,
      ),
    );
    expect(e.type, AppExceptionType.network);
    expect(e.isRetryable, isTrue);
  });

  test('5xx is server failure', () {
    final e = ErrorMapper.map(_response(503, {}));
    expect(e.type, AppExceptionType.server);
  });
}
