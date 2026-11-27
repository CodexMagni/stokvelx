import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/domain/auth_repository.dart';
import '../../shared/domain/models.dart';
import '../di/providers.dart';

enum SessionPhase { unknown, signedOut, signedIn }

/// Holds the signed-in session. A ChangeNotifier so go_router can listen to
/// it and re-run its auth guard.
class SessionController extends ChangeNotifier {
  SessionController(this._repo);

  final AuthRepository _repo;

  SessionPhase _phase = SessionPhase.unknown;
  Session? _session;
  bool _expiredNotice = false;

  SessionPhase get phase => _phase;
  Session? get session => _session;
  UserProfile? get user => _session?.user;

  /// True once after the backend reported an expired session.
  bool consumeExpiredNotice() {
    final v = _expiredNotice;
    _expiredNotice = false;
    return v;
  }

  Future<void> restore() async {
    _session = await _repo.restoreSession();
    _phase = _session == null ? SessionPhase.signedOut : SessionPhase.signedIn;
    notifyListeners();
  }

  Future<void> login({required LoginMethod method, required String identifier, required String password}) async {
    _session = await _repo.login(method: method, identifier: identifier, password: password);
    _phase = SessionPhase.signedIn;
    notifyListeners();
  }

  // ── Create account ─────────────────────────────────────────────────────────
  Future<RegistrationResult> register(RegistrationRequest request) => _repo.register(request);

  Future<void> resendCode(String phone) => _repo.resendCode(phone);

  /// Checks the SMS code. The session is stored securely but the app stays on
  /// the Verify screen until [adopt] is called (so the photo can upload first).
  Future<Session> verifyPhone({required String phone, required String code}) => _repo.verifyPhone(phone: phone, code: code);

  /// Uploads the profile photo for the session returned by [verifyPhone].
  Future<UserProfile> uploadPhoto(String filePath) => _repo.uploadPhoto(filePath);

  /// Signs the user in with a verified session; the router then opens Home.
  void adopt(Session session) {
    _session = session;
    _phase = SessionPhase.signedIn;
    notifyListeners();
  }

  Future<void> logout() async {
    await _repo.logout();
    _session = null;
    _phase = SessionPhase.signedOut;
    notifyListeners();
  }

  void markExpired() {
    if (_phase != SessionPhase.signedIn) return;
    _session = null;
    _phase = SessionPhase.signedOut;
    _expiredNotice = true;
    notifyListeners();
  }
}

final ChangeNotifierProvider<SessionController> sessionControllerProvider =
    ChangeNotifierProvider<SessionController>((ref) => SessionController(ref.watch(authRepositoryProvider)));
