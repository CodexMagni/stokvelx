import '../../../core/network/api_exception.dart';
import '../../../shared/data/mock_backend.dart';
import '../../../shared/domain/models.dart';
import '../domain/auth_repository.dart';

/// FOR WIDGET TESTS AND OFFLINE UI WORK ONLY — release builds refuse mock mode.
///
/// Login: any valid number/email with a password of 8+ characters;
/// "wrongpass" simulates a rejected login.
/// Sign-up mirrors the real API: the demo number +27824567890 is already
/// taken, the verification code is always 123456, wrong codes count down
/// and lock after 5, and an unverified account cannot log in.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._db);

  static const mockCode = '123456';
  static const takenPhone = '+27824567890';

  final MockBackend _db;
  Session? _session;
  final _pending = <String, ({RegistrationRequest request, int attempts})>{};
  final _active = <String, RegistrationRequest>{};

  @override
  Future<Session?> restoreSession() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final s = _session;
    if (s == null || s.isExpired) return null;
    return s;
  }

  @override
  Future<Session> login({required LoginMethod method, required String identifier, required String password}) async {
    await _db.delay();
    final pending = _pending.values.where((p) => p.request.phone == identifier || p.request.email == identifier).firstOrNull;
    if (pending != null && pending.request.password == password) {
      throw ApiException(ApiErrorKind.forbidden,
          statusCode: 403, code: 'phoneNotVerified', maskedPhone: _mask(pending.request.phone), message: 'Verify your mobile number first.');
    }
    if (password.length < 8 || password == 'wrongpass') {
      throw const ApiException(ApiErrorKind.unauthorized);
    }
    return _start(_db.user);
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _session = null;
  }

  @override
  Future<RegistrationResult> register(RegistrationRequest request) async {
    await _db.delay();
    if (request.phone == takenPhone || _active.containsKey(request.phone)) {
      throw const ApiException(ApiErrorKind.conflict,
          statusCode: 409, code: 'phoneTaken', message: 'An account with this mobile number already exists. Log in or reset your password.');
    }
    if (_active.values.any((r) => r.email == request.email)) {
      throw const ApiException(ApiErrorKind.conflict,
          statusCode: 409, code: 'emailTaken', message: 'An account with this email address already exists.');
    }
    _pending[request.phone] = (request: request, attempts: 0);
    return RegistrationResult(userId: 'mock-${request.phone}', otpSentTo: _mask(request.phone));
  }

  @override
  Future<Session> verifyPhone({required String phone, required String code}) async {
    await _db.delay();
    final p = _pending[phone];
    if (p == null) throw const ApiException(ApiErrorKind.validation, statusCode: 422, code: 'codeExpired');
    if (p.attempts >= 5) throw const ApiException(ApiErrorKind.validation, statusCode: 422, code: 'codeLocked', attemptsLeft: 0);
    if (code != mockCode) {
      final attempts = p.attempts + 1;
      _pending[phone] = (request: p.request, attempts: attempts);
      final left = 5 - attempts;
      throw ApiException(ApiErrorKind.validation, statusCode: 422, code: left > 0 ? 'codeWrong' : 'codeLocked', attemptsLeft: left);
    }
    _pending.remove(phone);
    _active[phone] = p.request;
    return _start(UserProfile(id: 'mock-$phone', fullName: p.request.fullName, phone: phone, idVerified: false));
  }

  @override
  Future<void> resendCode(String phone) async {
    await _db.delay();
    final p = _pending[phone];
    if (p != null) _pending[phone] = (request: p.request, attempts: 0);
  }

  @override
  Future<UserProfile> uploadPhoto(String filePath) async {
    await _db.delay();
    final s = _session;
    if (s == null) throw const ApiException(ApiErrorKind.unauthorized);
    final u = s.user;
    final updated = UserProfile(id: u.id, fullName: u.fullName, phone: u.phone, idVerified: u.idVerified, photoUrl: 'mock://photo');
    _session = s.copyWith(user: updated);
    return updated;
  }

  Session _start(UserProfile user) {
    final s = Session(token: 'mock-token', refreshToken: 'mock-refresh', user: user, expiresAt: DateTime.now().add(const Duration(hours: 8)));
    _session = s;
    return s;
  }

  static String _mask(String e164) => '${e164.substring(0, 5)}*****${e164.substring(e164.length - 2)}';
}
