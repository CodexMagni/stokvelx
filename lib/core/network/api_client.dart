import 'package:dio/dio.dart';

import '../../shared/domain/json.dart';
import 'api_exception.dart';

/// Thin wrapper around Dio for the StokvelX Node.js REST API.
/// Base URL comes from `--dart-define=API_BASE_URL=https://…`.
class ApiClient {
  ApiClient({required String baseUrl, required Future<String?> Function() tokenProvider, void Function()? onUnauthorized})
      : _dio = Dio(BaseOptions(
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
      onError: (e, handler) {
        if (e.response?.statusCode == 401) onUnauthorized?.call();
        handler.next(e);
      },
    ));
  }

  final Dio _dio;

  Future<Json> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => _dio.get<dynamic>(path, queryParameters: query));

  Future<List<Json>> getList(String path, {Map<String, dynamic>? query}) async {
    final res = await _guard(() => _dio.get<dynamic>(path, queryParameters: query));
    final data = res.data;
    if (data is List) return data.whereType<Map>().map((e) => Json.from(e)).toList();
    if (data is Map && data['items'] is List) {
      return (data['items'] as List).whereType<Map>().map((e) => Json.from(e)).toList();
    }
    return const [];
  }

  /// [idempotencyKey] makes repeated submissions (double taps, retries) safe.
  Future<Json> post(String path, {Object? body, String? idempotencyKey}) => _send(() => _dio.post<dynamic>(
        path,
        data: body,
        options: Options(headers: {if (idempotencyKey != null) 'Idempotency-Key': idempotencyKey}),
      ));

  Future<Json> postForm(String path, FormData form, {String? idempotencyKey}) => _send(() => _dio.post<dynamic>(
        path,
        data: form,
        options: Options(headers: {if (idempotencyKey != null) 'Idempotency-Key': idempotencyKey}),
      ));

  Future<Json> _send(Future<Response<dynamic>> Function() call) async {
    final res = await _guard(call);
    final data = res.data;
    if (data is Map) return Json.from(data);
    return <String, dynamic>{};
  }

  Future<Response<dynamic>> _guard(Future<Response<dynamic>> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  ApiException _map(DioException e) {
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
    final message = body is Map ? body['message']?.toString() : null;
    final kind = switch (code) {
      401 => ApiErrorKind.unauthorized,
      403 => ApiErrorKind.forbidden,
      404 => ApiErrorKind.notFound,
      409 => ApiErrorKind.conflict,
      400 || 422 => ApiErrorKind.validation,
      final int c when c >= 500 => ApiErrorKind.server,
      _ => ApiErrorKind.unknown,
    };
    return ApiException(kind, message: message, statusCode: code);
  }
}
