import '../../../core/network/api_client.dart';
import '../domain/governance_repository.dart';

class HttpGovernanceRepository implements GovernanceRepository {
  HttpGovernanceRepository(this._api);

  final ApiClient _api;

  @override
  Future<Proposal> proposal(String proposalId) async => Proposal.fromJson(await _api.get('/proposals/$proposalId'));

  @override
  Future<Proposal> vote(String proposalId, VoteChoice choice, {required String idempotencyKey}) async =>
      Proposal.fromJson(await _api.post('/proposals/$proposalId/votes', body: {'choice': choice.name}, idempotencyKey: idempotencyKey));

  @override
  Future<List<DecisionSummary>> recentDecisions(String groupId) async =>
      (await _api.getList('/groups/$groupId/proposals', query: {'status': 'closed', 'limit': 5}))
          .map(DecisionSummary.fromJson)
          .toList();
}
