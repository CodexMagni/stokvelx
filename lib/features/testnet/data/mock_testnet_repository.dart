import '../../../core/network/api_exception.dart';
import '../../../shared/data/mock_backend.dart';
import '../../../shared/domain/models.dart';
import '../domain/testnet_repository.dart';

class MockTestnetRepository implements TestnetRepository {
  MockTestnetRepository(this._db);

  final MockBackend _db;

  @override
  Future<TestnetTransaction?> latest(String groupId) async {
    await _db.delay();
    return _db.testnetTx;
  }

  @override
  Future<TestnetTransaction> byHash(String hash) async {
    await _db.delay();
    if (hash != _db.testnetTx.hash) throw const ApiException(ApiErrorKind.notFound);
    return _db.testnetTx;
  }
}
