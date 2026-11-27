/// Every failure the UI can show. Screens map [kind] to a localised message.
enum ApiErrorKind { network, unauthorized, forbidden, notFound, validation, conflict, tooManyRequests, server, unknown }

class ApiException implements Exception {
  const ApiException(
    this.kind, {
    this.message,
    this.statusCode,
    this.code,
    this.field,
    this.attemptsLeft,
    this.maskedPhone,
  });

  final ApiErrorKind kind;

  /// Message from the backend, already safe to show (validation errors).
  final String? message;
  final int? statusCode;

  /// Machine-readable reason from the backend, e.g. `phoneNotVerified`,
  /// `codeWrong`, `codeLocked`, `codeExpired`, `phoneTaken`, `emailTaken`.
  final String? code;

  /// The request field a 422 is about (e.g. `password`).
  final String? field;

  /// One-time-PIN tries left, when the backend knows.
  final int? attemptsLeft;

  /// Masked mobile number (e.g. `+2782*****90`) for `phoneNotVerified`.
  final String? maskedPhone;

  bool get isNetwork => kind == ApiErrorKind.network;

  @override
  String toString() => 'ApiException($kind, $statusCode, $code, $message)';
}
