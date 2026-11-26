import '../../../shared/data/mock_backend.dart';
import '../../../shared/domain/models.dart';
import '../domain/vault_repository.dart';

class MockVaultRepository implements VaultRepository {
  MockVaultRepository(this._db);

  final MockBackend _db;

  @override
  Future<VaultSummary> summary(String groupId) async {
    await _db.delay();
    _db.group(groupId);
    return VaultSummary(
      verifiedBalanceCents: _db.groupBalanceCents,
      collectedThisMonthCents: 900000,
      availableCents: 14275000,
      reservedCents: 1800000,
      outstandingLoansCents: 2350000,
      totalRepaymentsCents: 3120000,
      totalContributionsCents: 17100000,
      collectionRate: 0.94,
      pendingCount: _db.transactions.where((t) => t.ledger == Ledger.pendingZar).length,
    );
  }

  @override
  Future<List<TransactionRecord>> records(String groupId, Ledger ledger) async {
    await _db.delay();
    return _db.transactions.where((t) => t.ledger == ledger).toList()..sort((a, b) => b.at.compareTo(a.at));
  }

  @override
  Future<String> requestStatement(String groupId) async {
    await _db.delay();
    return 'https://example.invalid/statements/$groupId.pdf';
  }
}
