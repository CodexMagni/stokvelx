import '../../../core/network/api_client.dart';
import '../../../shared/domain/json.dart';
import '../domain/loan_repository.dart';

class HttpLoanRepository implements LoanRepository {
  HttpLoanRepository(this._api);

  final ApiClient _api;

  @override
  Future<LoansOverview> overview(String groupId) async => LoansOverview.fromJson(await _api.get('/groups/$groupId/loans'));

  @override
  Future<LoanStatus> apply(LoanApplication a) async {
    final j = await _api.post('/groups/${a.groupId}/loans/applications', body: a.toJson(), idempotencyKey: a.idempotencyKey);
    return readEnum(j, 'status', LoanStatus.values, LoanStatus.underReview);
  }
}
