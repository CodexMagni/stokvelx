import 'package:dio/dio.dart';

import '../../shared/domain/json.dart';
import 'api_exception.dart';

/// Thin wrapper around Dio for the StokvelX Node.js REST API.
/// Base URL comes from `--dart-define=API_BASE_URL=https://…`.
///
/// Session handling: when a signed-in call gets 401, the client asks
/// [refreshSession] once for a new access token and retries the call. Only if
/// that fails is [onUnauthorized] called (the app then shows the login screen).
class ApiClient {
  ApiClient({
    required String baseUrl,
    required Future<String?> Function() tokenProvider,
    Future<bool> Function()? refreshSession,
    void Function()? onUnauthorized,
    Dio? dio,
  })  : _refreshSession = refreshSession,
        _onUnauthorized = onUnauthorized,
        _dio = dio ??
            Dio(BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 20),
              contentType: 'application/json',
            )) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await tokenProvider();
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
    ));
  }

  final Dio _dio;
  final Future<bool> Function()? _refreshSession;
  final void Function()? _onUnauthorized;

  /// Calls made before anyone is signed in: a 401 there never means "session expired".
  static const _signInPaths = ['/auth/login', '/auth/register', '/auth/otp/', '/auth/password/', '/auth/refresh'];

  /// One refresh at a time, shared by every call that hit a 401 together.
  Future<bool>? _refreshing;

  Future<Json> get(String path, {Map<String, dynamic>? query}) =>
      _send(path, () => _dio.get<dynamic>(path, queryParameters: query));

  Future<List<Json>> getList(String path, {Map<String, dynamic>? query}) async {
    final res = await _guard(path, () => _dio.get<dynamic>(path, queryParameters: query));
    final data = res.data;
    if (data is List) return data.whereType<Map>().map((e) => Json.from(e)).toList();
    if (data is Map && data['items'] is List) {
      return (data['items'] as List).whereType<Map>().map((e) => Json.from(e)).toList();
    }
    return const [];
  }

  /// [idempotencyKey] makes repeated submissions (double taps, retries) safe.
  Future<Json> post(String path, {Object? body, String? idempotencyKey}) => _send(
      path,
      () => _dio.post<dynamic>(
            path,
            data: body,
            options: Options(headers: {if (idempotencyKey != null) 'Idempotency-Key': idempotencyKey}),
          ));

  /// [buildForm] is called again if the request is retried (a FormData can only be sent once).
  Future<Json> postForm(String path, FormData Function() buildForm, {String? idempotencyKey}) => _send(
      path,
      () => _dio.post<dynamic>(
            path,
            data: buildForm(),
            options: Options(headers: {if (idempotencyKey != null) 'Idempotency-Key': idempotencyKey}),
          ));

  Future<Json> putForm(String path, FormData Function() buildForm) =>
      _send(path, () => _dio.put<dynamic>(path, data: buildForm()));

  Future<Json> delete(String path) => _send(path, () => _dio.delete<dynamic>(path));

  Future<Json> _send(String path, Future<Response<dynamic>> Function() call) async {
    final res = await _guard(path, call);
    final data = res.data;
    if (data is Map) return Json.from(data);
    return <String, dynamic>{};
  }

  Future<Response<dynamic>> _guard(String path, Future<Response<dynamic>> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      // Sign-in endpoints answer 401 for a wrong password — that is not an expired session.
      final isSignInCall = _signInPaths.any(path.startsWith);
      if (e.response?.statusCode == 401 && !isSignInCall) {
        if (_refreshSession != null && await _refreshOnce()) {
          try {
            return await call();
          } on DioException catch (retry) {
            if (retry.response?.statusCode == 401) _onUnauthorized?.call();
            throw _map(retry);
          }
        }
        _onUnauthorized?.call();
      }
      throw _map(e);
    }
  }

  Future<bool> _refreshOnce() {
    final pending = _refreshing;
    if (pending != null) return pending;
    final started = _refreshSession!().catchError((Object _) => false).whenComplete(() => _refreshing = null);
    _refreshing = started;
    return started;
  }

  static ApiException _map(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ApiException(ApiErrorKind.network);
      default:
        break;
    }
    final code = e.response?.statusCode;
    final body = e.response?.data;
    final map = body is Map ? body : const {};
    final kind = switch (code) {
      401 => ApiErrorKind.unauthorized,
      403 => ApiErrorKind.forbidden,
      404 => ApiErrorKind.notFound,
      409 => ApiErrorKind.conflict,
      429 => ApiErrorKind.tooManyRequests,
      400 || 422 => ApiErrorKind.validation,
      final int c when c >= 500 => ApiErrorKind.server,
      _ => ApiErrorKind.unknown,
    };
    return ApiException(
      kind,
      message: map['message']?.toString(),
      statusCode: code,
      code: map['code']?.toString(),
      field: map['field']?.toString(),
      attemptsLeft: map['attemptsLeft'] is num ? (map['attemptsLeft'] as num).toInt() : null,
      maskedPhone: map['phone']?.toString(),
    );
  }
}
