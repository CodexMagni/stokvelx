import '../../../shared/domain/json.dart';
import '../../../shared/domain/models.dart';

class VaultSummary {
  const VaultSummary({
    required this.verifiedBalanceCents,
    required this.collectedThisMonthCents,
    required this.availableCents,
    required this.reservedCents,
    required this.outstandingLoansCents,
    required this.totalRepaymentsCents,
    required this.totalContributionsCents,
    required this.collectionRate,
    required this.pendingCount,
  });

  final int verifiedBalanceCents;
  final int collectedThisMonthCents;
  final int availableCents;
  final int reservedCents;
  final int outstandingLoansCents;
  final int totalRepaymentsCents;
  final int totalContributionsCents;

  /// 0–1 share of expected contributions received this cycle.
  final double collectionRate;
  final int pendingCount;

  factory VaultSummary.fromJson(Json j) => VaultSummary(
        verifiedBalanceCents: readInt(j, 'verifiedBalanceCents'),
        collectedThisMonthCents: readInt(j, 'collectedThisMonthCents'),
        availableCents: readInt(j, 'availableCents'),
        reservedCents: readInt(j, 'reservedCents'),
        outstandingLoansCents: readInt(j, 'outstandingLoansCents'),
        totalRepaymentsCents: readInt(j, 'totalRepaymentsCents'),
        totalContributionsCents: readInt(j, 'totalContributionsCents'),
        collectionRate: readDouble(j, 'collectionRate'),
        pendingCount: readInt(j, 'pendingCount'),
      );
}

abstract interface class VaultRepository {
  Future<VaultSummary> summary(String groupId);

  /// Verified or pending rand records. Testnet records come from TestnetRepository.
  Future<List<TransactionRecord>> records(String groupId, Ledger ledger);

  /// Returns a URL to the generated PDF statement.
  Future<String> requestStatement(String groupId);
}
