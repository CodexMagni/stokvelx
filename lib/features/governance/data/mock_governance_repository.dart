import '../../../core/network/api_exception.dart';
import '../../../shared/data/mock_backend.dart';
import '../domain/governance_repository.dart';

class MockGovernanceRepository implements GovernanceRepository {
  MockGovernanceRepository(this._db);

  final MockBackend _db;

  @override
  Future<Proposal> proposal(String proposalId) async {
    await _db.delay();
    if (proposalId != _db.proposal.id) throw const ApiException(ApiErrorKind.notFound);
    return _db.proposal;
  }

  @override
  Future<Proposal> vote(String proposalId, VoteChoice choice, {required String idempotencyKey}) async {
    await _db.delay();
    return _db.idempotent(idempotencyKey, () {
      final p = _db.proposal;
      if (p.myVote != null) throw const ApiException(ApiErrorKind.conflict);
      _db.proposal = Proposal(
        id: p.id,
        type: p.type,
        title: p.title,
        description: p.description,
        proposerName: p.proposerName,
        proposerRole: p.proposerRole,
        createdAt: p.createdAt,
        closesAt: p.closesAt,
        eligibleVoters: p.eligibleVoters,
        approve: p.approve + (choice == VoteChoice.approve ? 1 : 0),
        reject: p.reject + (choice == VoteChoice.reject ? 1 : 0),
        abstain: p.abstain + (choice == VoteChoice.abstain ? 1 : 0),
        ruleText: p.ruleText,
        status: p.status,
        myVote: choice,
        signoffs: p.signoffs,
      );
      return _db.proposal;
    });
  }

  @override
  Future<List<DecisionSummary>> recentDecisions(String groupId) async {
    await _db.delay();
    return _db.decisions;
  }
}
