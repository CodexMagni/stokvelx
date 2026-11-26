/// Every failure the UI can show. Screens map [kind] to a localised message.
enum ApiErrorKind { network, unauthorized, forbidden, notFound, validation, conflict, server, unknown }

class ApiException implements Exception {
  const ApiException(this.kind, {this.message, this.statusCode});

  final ApiErrorKind kind;

  /// Message from the backend, already safe to show (validation errors).
  final String? message;
  final int? statusCode;

  bool get isNetwork => kind == ApiErrorKind.network;

  @override
  String toString() => 'ApiException($kind, $statusCode, $message)';
}
