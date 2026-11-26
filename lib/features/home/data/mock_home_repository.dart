import '../../../shared/data/mock_backend.dart';
import '../domain/home_repository.dart';

class MockHomeRepository implements HomeRepository {
  MockHomeRepository(this._db);

  final MockBackend _db;

  @override
  Future<HomeDashboard> dashboard(String groupId) async {
    await _db.delay();
    _db.group(groupId);
    final recent = [..._db.transactions]..sort((a, b) => b.at.compareTo(a.at));
    return HomeDashboard(
      groupBalanceCents: _db.groupBalanceCents,
      myContributionsCents: _db.myContributionsCents,
      goalCents: _db.goalCents,
      goalDate: _db.goalDate,
      testnetBalance: _db.testnetBalance,
      unreadNotifications: 3,
      recent: recent.take(4).toList(),
      pulse: _db.pulse,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<PulseItem> toggleReaction(String groupId, String pulseId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final i = _db.pulse.indexWhere((p) => p.id == pulseId);
    final p = _db.pulse[i];
    final updated = p.copyWith(reactedByMe: !p.reactedByMe, reactions: p.reactions + (p.reactedByMe ? -1 : 1));
    _db.pulse = [..._db.pulse]..[i] = updated;
    return updated;
  }

  @override
  Future<void> sendEncouragement(String groupId, String pulseId) => _db.delay();
}
