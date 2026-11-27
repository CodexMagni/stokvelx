import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/domain/json.dart';
import '../../../shared/domain/models.dart';
import '../domain/auth_repository.dart';

/// Tokens live in the platform keychain/keystore, never in plain preferences.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, this._storage);

  final ApiClient _api;
  final FlutterSecureStorage _storage;

  static const _tokenKey = 'sx_token';
  static const _refreshKey = 'sx_refresh_token';

  static Future<String?> readToken(FlutterSecureStorage storage) => storage.read(key: _tokenKey);

  /// Exchanges the stored refresh token for a new session (the server rotates
  /// it). Uses its own Dio so it never goes through the 401 handling it serves.
  /// Returns false if there is no valid refresh token: the user must log in.
  static Future<bool> refreshTokens(FlutterSecureStorage storage, String baseUrl, {Dio? dio}) async {
    final refresh = await storage.read(key: _refreshKey);
    if (refresh == null) return false;
    final client = dio ?? Dio(BaseOptions(baseUrl: baseUrl, connectTimeout: const Duration(seconds: 10)));
    try {
      final res = await client.post<dynamic>('/auth/refresh', data: {'refreshToken': refresh});
      final data = res.data;
      if (data is! Map || data['token'] == null || data['refreshToken'] == null) return false;
      await _save(storage, data['token'].toString(), data['refreshToken'].toString());
      return true;
    } on DioException catch (e) {
      // A refused refresh token is dead; a network error is not (try again later).
      if (e.response?.statusCode == 401) await _clear(storage);
      return false;
    }
  }

  static Future<void> _save(FlutterSecureStorage storage, String token, String? refreshToken) async {
    await storage.write(key: _tokenKey, value: token);
    if (refreshToken != null) await storage.write(key: _refreshKey, value: refreshToken);
  }

  static Future<void> _clear(FlutterSecureStorage storage) async {
    await storage.delete(key: _tokenKey);
    await storage.delete(key: _refreshKey);
  }

  Future<Session> _adopt(Json j) async {
    final s = Session.fromJson(j);
    await _save(_storage, s.token, s.refreshToken);
    return s;
  }

  @override
  Future<Session?> restoreSession() async {
    if (await _storage.read(key: _tokenKey) == null) return null;
    try {
      final j = await _api.get('/auth/session');
      // Read the token after the call: the client may have refreshed it.
      final token = await _storage.read(key: _tokenKey);
      if (token == null) return null;
      final s = Session.fromJson({...j, 'token': token});
      if (s.isExpired) {
        await _clear(_storage);
        return null;
      }
      return s;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Session> login({required LoginMethod method, required String identifier, required String password}) async =>
      _adopt(await _api.post('/auth/login', body: {'method': method.name, 'identifier': identifier, 'password': password}));

  @override
  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } finally {
      await _clear(_storage);
    }
  }

  @override
  Future<RegistrationResult> register(RegistrationRequest request) async =>
      RegistrationResult.fromJson(await _api.post('/auth/register', body: request.toJson()));

  @override
  Future<Session> verifyPhone({required String phone, required String code}) async =>
      _adopt(await _api.post('/auth/otp/verify', body: {'phone': phone, 'code': code}));

  @override
  Future<void> resendCode(String phone) async {
    await _api.post('/auth/otp/resend', body: {'phone': phone});
  }

  @override
  Future<UserProfile> uploadPhoto(String filePath) async => UserProfile.fromJson(
        await _api.putForm('/me/photo', () => FormData.fromMap({'photo': MultipartFile.fromFileSync(filePath)})),
      );
}
