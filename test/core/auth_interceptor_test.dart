import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundify/core/network/auth_interceptor.dart';
import 'package:soundify/core/network/request_flags.dart';
import 'package:soundify/core/storage/token_storage.dart';
import 'package:soundify/shared/models/token_pair.dart';

/// In-memory server that accepts only the latest access token and rotates refresh tokens.
class FakeServer implements HttpClientAdapter {
  FakeServer({this.refreshStatus = 200});

  int refreshStatus;
  int refreshCalls = 0;
  int generation = 0;
  final List<String?> seenAuth = [];

  String get validAccess => 'access-$generation';
  String get validRefresh => 'refresh-$generation';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (options.path == AuthInterceptor.refreshPath) {
      refreshCalls++;
      final body = await utf8.decoder
          .bind(requestStream!.map((c) => c.toList()))
          .join();
      final sent = (jsonDecode(body) as Map)['refresh'];
      if (refreshStatus != 200 || sent != validRefresh) {
        return _json(refreshStatus == 200 ? 401 : refreshStatus, {
          'error': {'code': 'token_not_valid', 'message': 'x', 'details': {}},
        });
      }
      generation++;
      return _json(200, {'access': validAccess, 'refresh': validRefresh});
    }
    final auth = options.headers['Authorization'] as String?;
    seenAuth.add(auth);
    if (auth != 'Bearer $validAccess') {
      return _json(401, {
        'error': {'code': 'token_not_valid', 'message': 'x', 'details': {}},
      });
    }
    return _json(200, {'ok': true});
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

/// Secure storage stand-in backed by a map.
class MemorySecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> data = {};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => data[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => value == null ? data.remove(key) : data[key] = value;

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => data.remove(key);
}

void main() {
  late FakeServer server;
  late TokenStorage storage;
  late Dio dio;
  late int expiredCount;

  Future<void> setUpClient({int refreshStatus = 200}) async {
    server = FakeServer(refreshStatus: refreshStatus);
    storage = TokenStorage(MemorySecureStorage());
    expiredCount = 0;
    dio = Dio(BaseOptions(baseUrl: 'https://test'))..httpClientAdapter = server;
    final refreshDio = Dio(BaseOptions(baseUrl: 'https://test'))
      ..httpClientAdapter = server;
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        storage: storage,
        onSessionExpired: () => expiredCount++,
      ),
    );
  }

  test('attaches the bearer token', () async {
    await setUpClient();
    await storage.save(
      TokenPair(access: server.validAccess, refresh: server.validRefresh),
    );
    await dio.get<dynamic>('/users/me');
    expect(server.seenAuth.single, 'Bearer access-0');
    expect(server.refreshCalls, 0);
  });

  test('skipAuth sends no token', () async {
    await setUpClient();
    await storage.save(const TokenPair(access: 'a', refresh: 'r'));
    await expectLater(
      dio.get<dynamic>('/auth/login', options: RequestFlags.public),
      throwsA(isA<DioException>()),
    );
    expect(server.seenAuth.single, isNull);
    expect(server.refreshCalls, 0);
  });

  test('expired access token is refreshed and request retried', () async {
    await setUpClient();
    await storage.save(
      TokenPair(access: 'stale', refresh: server.validRefresh),
    );
    final res = await dio.get<Map<String, dynamic>>('/users/me');
    expect(res.data!['ok'], isTrue);
    expect(server.refreshCalls, 1);
    expect((await storage.read())!.access, 'access-1');
    expect((await storage.read())!.refresh, 'refresh-1');
  });

  test('concurrent 401s share a single refresh', () async {
    await setUpClient();
    await storage.save(
      TokenPair(access: 'stale', refresh: server.validRefresh),
    );
    final results = await Future.wait([
      dio.get<dynamic>('/tracks/featured'),
      dio.get<dynamic>('/favorites'),
      dio.get<dynamic>('/playlists'),
    ]);
    expect(results.map((r) => r.statusCode), everyElement(200));
    expect(server.refreshCalls, 1);
    expect(expiredCount, 0);
  });

  test('rejected refresh token clears session and signals expiry', () async {
    await setUpClient(refreshStatus: 401);
    await storage.save(const TokenPair(access: 'stale', refresh: 'revoked'));
    await expectLater(
      dio.get<dynamic>('/users/me'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(await storage.read(), isNull);
    expect(expiredCount, 1);
  });

  test('server error during refresh keeps the session', () async {
    await setUpClient(refreshStatus: 503);
    await storage.save(const TokenPair(access: 'stale', refresh: 'r'));
    await expectLater(
      dio.get<dynamic>('/users/me'),
      throwsA(isA<DioException>()),
    );
    expect(await storage.read(), isNotNull);
    expect(expiredCount, 0);
  });
}
