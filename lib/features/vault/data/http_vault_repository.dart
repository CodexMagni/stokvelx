import '../../../core/network/api_client.dart';
import '../../../shared/domain/models.dart';
import '../domain/vault_repository.dart';

class HttpVaultRepository implements VaultRepository {
  HttpVaultRepository(this._api);

  final ApiClient _api;

  @override
  Future<VaultSummary> summary(String groupId) async => VaultSummary.fromJson(await _api.get('/groups/$groupId/vault'));

  @override
  Future<List<TransactionRecord>> records(String groupId, Ledger ledger) async =>
      (await _api.getList('/groups/$groupId/transactions', query: {'ledger': ledger.name}))
          .map(TransactionRecord.fromJson)
          .toList();

  @override
  Future<String> requestStatement(String groupId) async =>
      (await _api.post('/groups/$groupId/statements'))['url']?.toString() ?? '';
}
