import 'dart:async';

import 'package:dio/dio.dart';

import '../../shared/models/token_pair.dart';
import '../storage/token_storage.dart';
import 'request_flags.dart';

/// Attaches the bearer token and transparently refreshes it on 401.
///
/// Refresh tokens are single-use on the server, so concurrent 401s share one
/// in-flight refresh instead of each spending the refresh token.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required this._refreshDio,
    required this._storage,
    required this._onSessionExpired,
  });

  static const String refreshPath = '/auth/token/refresh';

  final Dio _dio;
  final Dio _refreshDio;
  final TokenStorage _storage;
  final void Function() _onSessionExpired;
  Future<TokenPair?>? _refreshing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[RequestFlags.skipAuth] != true) {
      final tokens = await _storage.read();
      if (tokens != null) {
        options.headers['Authorization'] = 'Bearer ${tokens.access}';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final canRefresh =
        err.response?.statusCode == 401 &&
        options.extra[RequestFlags.skipAuth] != true &&
        options.extra[RequestFlags.retried] != true;
    if (!canRefresh) return handler.next(err);

    final current = await _storage.read();
    if (current == null) return handler.next(err);

    try {
      final sentHeader = options.headers['Authorization'];
      final alreadyRefreshed =
          sentHeader != null && sentHeader != 'Bearer ${current.access}';
      final tokens = alreadyRefreshed ? current : await _refresh(current);
      if (tokens == null) return handler.next(err);

      options.headers['Authorization'] = 'Bearer ${tokens.access}';
      options.extra[RequestFlags.retried] = true;
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// Runs at most one refresh at a time; returns null when the session ended.
  Future<TokenPair?> _refresh(TokenPair current) {
    return _refreshing ??= _doRefresh(current).whenComplete(() {
      _refreshing = null;
    });
  }

  Future<TokenPair?> _doRefresh(TokenPair current) async {
    try {
      final response = await _refreshDio.post<Map<String, dynamic>>(
        refreshPath,
        data: {'refresh': current.refresh},
      );
      final tokens = TokenPair.fromJson(response.data!);
      await _storage.save(tokens);
      return tokens;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 400 || status == 401 || status == 403) {
        await _storage.clear();
        _onSessionExpired();
        return null;
      }
      rethrow;
    }
  }
}
