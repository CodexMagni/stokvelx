import '../../../shared/domain/json.dart';
import '../../../shared/domain/models.dart';

enum PaymentMethod { payShap, eft }

class PaymentInstructions {
  const PaymentInstructions({
    required this.groupName,
    required this.frequency,
    required this.defaultAmountCents,
    required this.dueDate,
    required this.accountName,
    required this.bankName,
    required this.accountNumber,
    required this.reference,
  });

  final String groupName;
  final ContributionFrequency frequency;
  final int defaultAmountCents;
  final DateTime dueDate;
  final String accountName;
  final String bankName;
  final String accountNumber;

  /// The member's unique payment reference, used for reconciliation.
  final String reference;

  factory PaymentInstructions.fromJson(Json j) => PaymentInstructions(
        groupName: readString(j, 'groupName'),
        frequency: readEnum(j, 'frequency', ContributionFrequency.values, ContributionFrequency.monthly),
        defaultAmountCents: readInt(j, 'defaultAmountCents'),
        dueDate: readDate(j, 'dueDate'),
        accountName: readString(j, 'accountName'),
        bankName: readString(j, 'bankName'),
        accountNumber: readString(j, 'accountNumber'),
        reference: readString(j, 'reference'),
      );
}

class ContributionSubmission {
  const ContributionSubmission({
    required this.groupId,
    required this.amountCents,
    required this.method,
    required this.idempotencyKey,
    this.proofFilePath,
  });

  final String groupId;
  final int amountCents;
  final PaymentMethod method;
  final String idempotencyKey;
  final String? proofFilePath;

  Json toJson() => {
        'groupId': groupId,
        'amountCents': amountCents,
        'method': method.name,
        'idempotencyKey': idempotencyKey,
        if (proofFilePath != null) 'proofFilePath': proofFilePath,
      };

  factory ContributionSubmission.fromJson(Json j) => ContributionSubmission(
        groupId: readString(j, 'groupId'),
        amountCents: readInt(j, 'amountCents'),
        method: readEnum(j, 'method', PaymentMethod.values, PaymentMethod.eft),
        idempotencyKey: readString(j, 'idempotencyKey'),
        proofFilePath: readStringOrNull(j, 'proofFilePath'),
      );
}

abstract interface class ContributionRepository {
  Future<PaymentInstructions> instructions(String groupId);

  /// Records a Pending payment. It becomes Confirmed only after the treasurer
  /// reconciles it against the bank record.
  Future<TransactionRecord> submit(ContributionSubmission submission);
}
