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
