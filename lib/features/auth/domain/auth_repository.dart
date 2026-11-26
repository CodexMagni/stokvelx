import '../../../shared/domain/json.dart';
import '../../../shared/domain/models.dart';

class Session {
  const Session({required this.token, required this.user, required this.expiresAt});

  final String token;
  final UserProfile user;
  final DateTime expiresAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  factory Session.fromJson(Json j) => Session(
        token: readString(j, 'token'),
        user: UserProfile.fromJson(Json.from(j['user'] as Map? ?? const {})),
        expiresAt: readDate(j, 'expiresAt'),
      );
}

enum LoginMethod { mobile, email }

abstract interface class AuthRepository {
  /// Returns the stored session if it is still valid, otherwise null.
  Future<Session?> restoreSession();

  /// [identifier] is an E.164 SA mobile number or an email address.
  Future<Session> login({required LoginMethod method, required String identifier, required String password});

  Future<void> logout();
}
