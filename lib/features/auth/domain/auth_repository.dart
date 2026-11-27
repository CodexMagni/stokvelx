import '../../../shared/domain/json.dart';
import '../../../shared/domain/models.dart';

class Session {
  const Session({required this.token, required this.user, required this.expiresAt, this.refreshToken});

  final String token;
  final UserProfile user;
  final DateTime expiresAt;

  /// Long-lived token used once to get a new [token] when it expires.
  /// Stored only in secure storage; null for a restored session view.
  final String? refreshToken;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Session copyWith({UserProfile? user}) =>
      Session(token: token, user: user ?? this.user, expiresAt: expiresAt, refreshToken: refreshToken);

  factory Session.fromJson(Json j) => Session(
        token: readString(j, 'token'),
        user: UserProfile.fromJson(Json.from(j['user'] as Map? ?? const {})),
        expiresAt: readDate(j, 'expiresAt'),
        refreshToken: readStringOrNull(j, 'refreshToken'),
      );
}

enum LoginMethod { mobile, email }

/// What a person types on the Create account screen.
class RegistrationRequest {
  const RegistrationRequest({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    required this.acceptedTermsVersion,
    required this.acceptedPrivacyVersion,
  });

  final String fullName;

  /// Already trimmed and lower-cased.
  final String email;

  /// E.164, e.g. +27824567890.
  final String phone;
  final String password;
  final String acceptedTermsVersion;
  final String acceptedPrivacyVersion;

  Json toJson() => {
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'password': password,
        'acceptedTermsVersion': acceptedTermsVersion,
        'acceptedPrivacyVersion': acceptedPrivacyVersion,
      };
}

class RegistrationResult {
  const RegistrationResult({required this.userId, required this.otpSentTo});

  final String userId;

  /// Masked number the code was sent to, e.g. +2782*****90.
  final String otpSentTo;

  factory RegistrationResult.fromJson(Json j) =>
      RegistrationResult(userId: readString(j, 'userId'), otpSentTo: readString(j, 'otpSentTo'));
}

abstract interface class AuthRepository {
  /// Returns the stored session if it is still valid, otherwise null.
  Future<Session?> restoreSession();

  /// [identifier] is an E.164 SA mobile number or an email address.
  Future<Session> login({required LoginMethod method, required String identifier, required String password});

  Future<void> logout();

  /// Creates an unverified account and sends a 6-digit code by SMS.
  Future<RegistrationResult> register(RegistrationRequest request);

  /// Checks the SMS code; on success the account is active and the session is stored.
  Future<Session> verifyPhone({required String phone, required String code});

  /// Sends a new verification code (the API limits how often).
  Future<void> resendCode(String phone);

  /// Uploads (or replaces) the signed-in user's profile photo.
  Future<UserProfile> uploadPhoto(String filePath);
}
