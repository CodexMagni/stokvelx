import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../shared/domain/models.dart';
import '../domain/contribution_repository.dart';

class HttpContributionRepository implements ContributionRepository {
  HttpContributionRepository(this._api);

  final ApiClient _api;

  @override
  Future<PaymentInstructions> instructions(String groupId) async =>
      PaymentInstructions.fromJson(await _api.get('/groups/$groupId/contributions/instructions'));

  @override
  Future<TransactionRecord> submit(ContributionSubmission s) async {
    final fields = <String, dynamic>{
      'amountCents': s.amountCents,
      'method': s.method.name,
      if (s.proofFilePath != null) 'proof': await MultipartFile.fromFile(s.proofFilePath!),
    };
    final j = await _api.postForm(
      '/groups/${s.groupId}/contributions',
      FormData.fromMap(fields),
      idempotencyKey: s.idempotencyKey,
    );
    return TransactionRecord.fromJson(j);
  }
}
