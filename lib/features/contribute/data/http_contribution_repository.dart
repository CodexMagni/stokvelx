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
    // Built fresh for each attempt: a FormData can only be sent once, and a
    // retry after a session refresh reuses the same idempotency key.
    FormData build() => FormData.fromMap({
          'amountCents': s.amountCents,
          'method': s.method.name,
          if (s.proofFilePath != null) 'proof': MultipartFile.fromFileSync(s.proofFilePath!),
        });
    final j = await _api.postForm('/groups/${s.groupId}/contributions', build, idempotencyKey: s.idempotencyKey);
    return TransactionRecord.fromJson(j);
  }
}
