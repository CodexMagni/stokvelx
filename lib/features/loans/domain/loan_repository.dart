import '../../../shared/domain/json.dart';
import 'loan_calculator.dart';

enum LoanStatus { underReview, approved, rejected, disbursed, repaying, settled }

class ActiveLoan {
  const ActiveLoan({
    required this.id,
    required this.totalCents,
    required this.remainingCents,
    required this.instalmentsPaid,
    required this.instalments,
    required this.nextDueDate,
    required this.status,
  });

  final String id;
  final int totalCents;
  final int remainingCents;
  final int instalmentsPaid;
  final int instalments;
  final DateTime? nextDueDate;
  final LoanStatus status;

  double get progress => totalCents == 0 ? 0 : ((totalCents - remainingCents) / totalCents).clamp(0, 1).toDouble();

  factory ActiveLoan.fromJson(Json j) => ActiveLoan(
        id: readString(j, 'id'),
        totalCents: readInt(j, 'totalCents'),
        remainingCents: readInt(j, 'remainingCents'),
        instalmentsPaid: readInt(j, 'instalmentsPaid'),
        instalments: readInt(j, 'instalments'),
        nextDueDate: readDateOrNull(j, 'nextDueDate'),
        status: readEnum(j, 'status', LoanStatus.values, LoanStatus.underReview),
      );
}

/// The group's configured loan rules (from its constitution).
class LoanPolicy {
  const LoanPolicy({
    required this.ratePercent,
    required this.method,
    required this.minCents,
    required this.maxCents,
    required this.stepCents,
    required this.guarantorsWithCapacity,
  });

  final double ratePercent;
  final ChargeMethod method;
  final int minCents;
  final int maxCents;
  final int stepCents;
  final int guarantorsWithCapacity;

  factory LoanPolicy.fromJson(Json j) => LoanPolicy(
        ratePercent: readDouble(j, 'ratePercent', 5),
        method: readEnum(j, 'method', ChargeMethod.values, ChargeMethod.flat),
        minCents: readInt(j, 'minCents', 50000),
        maxCents: readInt(j, 'maxCents', 2000000),
        stepCents: readInt(j, 'stepCents', 50000),
        guarantorsWithCapacity: readInt(j, 'guarantorsWithCapacity'),
      );
}

class LoansOverview {
  const LoansOverview({required this.activeLoan, required this.policy});

  final ActiveLoan? activeLoan;
  final LoanPolicy policy;

  factory LoansOverview.fromJson(Json j) => LoansOverview(
        activeLoan: j['activeLoan'] is Map ? ActiveLoan.fromJson(Json.from(j['activeLoan'] as Map)) : null,
        policy: LoanPolicy.fromJson(Json.from(j['policy'] as Map? ?? const {})),
      );
}

class LoanApplication {
  const LoanApplication({
    required this.groupId,
    required this.principalCents,
    required this.months,
    required this.idempotencyKey,
    this.guarantorIds = const [],
  });

  final String groupId;
  final int principalCents;
  final int months;
  final String idempotencyKey;
  final List<String> guarantorIds;

  Json toJson() => {
        'groupId': groupId,
        'principalCents': principalCents,
        'months': months,
        'guarantorIds': guarantorIds,
      };
}

abstract interface class LoanRepository {
  Future<LoansOverview> overview(String groupId);

  /// Creates an application in Under Review. Only the administrator can approve.
  Future<LoanStatus> apply(LoanApplication application);
}
