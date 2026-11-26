import '../../../shared/data/mock_backend.dart';
import '../../../shared/domain/models.dart';
import '../domain/contribution_repository.dart';

class MockContributionRepository implements ContributionRepository {
  MockContributionRepository(this._db);

  final MockBackend _db;

  @override
  Future<PaymentInstructions> instructions(String groupId) async {
    await _db.delay();
    final g = _db.group(groupId);
    return PaymentInstructions(
      groupName: g.name,
      frequency: g.frequency,
      defaultAmountCents: g.contributionCents,
      dueDate: _db.nextDueDate,
      accountName: g.name,
      // Real details come from the backend; placeholders in mock mode.
      bankName: '[GROUP BANK]',
      accountNumber: '[ACCOUNT NUMBER]',
      reference: 'SVX-UBU-TM-0412',
    );
  }

  @override
  Future<TransactionRecord> submit(ContributionSubmission s) async {
    await _db.delay();
    return _db.idempotent(s.idempotencyKey, () {
      final record = TransactionRecord(
        id: 'c_${s.idempotencyKey.substring(0, 8)}',
        kind: TransactionKind.contribution,
        title: 'Monthly contribution',
        subtitle: '${_db.user.fullName} · ${s.method == PaymentMethod.payShap ? 'PayShap' : 'EFT'}',
        amountCents: s.amountCents,
        at: DateTime.now(),
        reference: 'SVX-UBU-TM-0412',
        // Always pending: only the treasurer's reconciliation confirms it.
        status: TransactionStatus.pendingCheck,
        ledger: Ledger.pendingZar,
      );
      _db.transactions.insert(0, record);
      return record;
    });
  }
}
