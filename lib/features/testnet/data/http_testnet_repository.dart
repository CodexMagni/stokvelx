import '../../../core/network/api_client.dart';
import '../../../shared/domain/models.dart';
import '../domain/testnet_repository.dart';

/// The backend verifies Fuji transactions on-chain; the app only displays them.
class HttpTestnetRepository implements TestnetRepository {
  HttpTestnetRepository(this._api);

  final ApiClient _api;

  @override
  Future<TestnetTransaction?> latest(String groupId) async {
    final list = await _api.getList('/groups/$groupId/testnet/transactions', query: {'limit': 1});
    return list.isEmpty ? null : TestnetTransaction.fromJson(list.first);
  }

  @override
  Future<TestnetTransaction> byHash(String hash) async =>
      TestnetTransaction.fromJson(await _api.get('/testnet/transactions/$hash'));
}
