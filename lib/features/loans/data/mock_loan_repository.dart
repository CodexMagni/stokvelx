import '../../../shared/data/mock_backend.dart';
import '../domain/loan_calculator.dart';
import '../domain/loan_repository.dart';

class MockLoanRepository implements LoanRepository {
  MockLoanRepository(this._db);

  final MockBackend _db;

  @override
  Future<LoansOverview> overview(String groupId) async {
    await _db.delay();
    _db.group(groupId);
    return LoansOverview(
      activeLoan: ActiveLoan(
        id: 'l1',
        totalCents: 525000,
        remainingCents: 175000,
        instalmentsPaid: 2,
        instalments: 3,
        nextDueDate: _db.nextDueDate,
        status: LoanStatus.repaying,
      ),
      policy: const LoanPolicy(
        ratePercent: 5,
        method: ChargeMethod.flat,
        minCents: 50000,
        maxCents: 2000000,
        stepCents: 50000,
        guarantorsWithCapacity: 2,
      ),
    );
  }

  @override
  Future<LoanStatus> apply(LoanApplication a) async {
    await _db.delay();
    return _db.idempotent(a.idempotencyKey, () => LoanStatus.underReview);
  }
}
