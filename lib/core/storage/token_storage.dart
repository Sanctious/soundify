import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../shared/models/token_pair.dart';

/// Persists the token pair in the platform keystore and caches it in memory.
class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _accessKey = 'auth.access_token';
  static const String _refreshKey = 'auth.refresh_token';

  final FlutterSecureStorage _storage;
  TokenPair? _cache;
  bool _loaded = false;

  /// Returns the stored tokens, or null when no session exists.
  Future<TokenPair?> read() async {
    if (_loaded) return _cache;
    final access = await _storage.read(key: _accessKey);
    final refresh = await _storage.read(key: _refreshKey);
    _cache = (access != null && refresh != null)
        ? TokenPair(access: access, refresh: refresh)
        : null;
    _loaded = true;
    return _cache;
  }

  /// Stores [tokens], replacing any previous pair.
  Future<void> save(TokenPair tokens) async {
    await _storage.write(key: _accessKey, value: tokens.access);
    await _storage.write(key: _refreshKey, value: tokens.refresh);
    _cache = tokens;
    _loaded = true;
  }

  /// Removes the stored tokens.
  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    _cache = null;
    _loaded = true;
  }
}
