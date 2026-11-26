import '../../../shared/domain/models.dart';

abstract interface class TestnetRepository {
  /// The latest Fuji transaction for the group's testnet vault, if any.
  Future<TestnetTransaction?> latest(String groupId);

  Future<TestnetTransaction> byHash(String hash);
}
