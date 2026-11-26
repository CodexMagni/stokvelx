import '../../../core/network/api_exception.dart';
import '../../../shared/data/mock_backend.dart';
import '../domain/auth_repository.dart';

/// Accepts any valid number/email with a password of 8+ characters.
/// "wrongpass" simulates a rejected login.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._db);

  final MockBackend _db;
  Session? _session;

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
    if (password.length < 8 || password == 'wrongpass') {
      throw const ApiException(ApiErrorKind.unauthorized);
    }
    final s = Session(token: 'mock-token', user: _db.user, expiresAt: DateTime.now().add(const Duration(hours: 8)));
    _session = s;
    return s;
  }

  @override
  Future<void> logout() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _session = null;
  }
}
