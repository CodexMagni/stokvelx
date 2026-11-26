import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/domain/json.dart';
import '../domain/auth_repository.dart';

/// Tokens live in the platform keychain/keystore, never in plain preferences.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, this._storage);

  final ApiClient _api;
  final FlutterSecureStorage _storage;

  static const _tokenKey = 'sx_token';

  static Future<String?> readToken(FlutterSecureStorage storage) => storage.read(key: _tokenKey);

  @override
  Future<Session?> restoreSession() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null) return null;
    try {
      final j = await _api.get('/auth/session');
      final s = Session.fromJson({...j, 'token': token});
      if (s.isExpired) {
        await _storage.delete(key: _tokenKey);
        return null;
      }
      return s;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Session> login({required LoginMethod method, required String identifier, required String password}) async {
    final Json j = await _api.post('/auth/login', body: {
      'method': method.name,
      'identifier': identifier,
      'password': password,
    });
    final s = Session.fromJson(j);
    await _storage.write(key: _tokenKey, value: s.token);
    return s;
  }

  @override
  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } finally {
      await _storage.delete(key: _tokenKey);
    }
  }
}
