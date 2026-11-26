import 'json.dart';

/// Roles are enforced by the backend; the app only uses them to hide actions.
enum MemberRole { administrator, treasurer, chairperson, secretary, member }

enum MemberStatus { active, pending, atRisk, suspended, resigned, removed }

enum StokvelCategory {
  grocery,
  burial,
  savings,
  investment,
  rotational,
  schoolFees,
  property,
  holiday,
  emergency,
  custom,
}

enum ContributionFrequency { weekly, fortnightly, monthly, custom }

class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.idVerified,
    this.photoUrl,
  });

  final String id;
  final String fullName;
  final String phone;
  final bool idVerified;
  final String? photoUrl;

  String get firstName => fullName.split(' ').first;

  factory UserProfile.fromJson(Json j) => UserProfile(
        id: readString(j, 'id'),
        fullName: readString(j, 'fullName'),
        phone: readString(j, 'phone'),
        idVerified: readBool(j, 'idVerified'),
        photoUrl: readStringOrNull(j, 'photoUrl'),
      );
}

/// A group the signed-in user belongs to, with their role in it.
class GroupSummary {
  const GroupSummary({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.myRole,
    required this.myStatus,
    required this.contributionCents,
    required this.frequency,
    required this.memberCount,
    required this.memberLimit,
  });

  final String id;
  final String name;
  final StokvelCategory category;
  final String area;
  final MemberRole myRole;
  final MemberStatus myStatus;
  final int contributionCents;
  final ContributionFrequency frequency;
  final int memberCount;
  final int memberLimit;

  bool get isAdmin => myRole == MemberRole.administrator;
  bool get canManageMembers => myRole == MemberRole.administrator || myRole == MemberRole.treasurer;
  bool get isActiveMember => myStatus == MemberStatus.active;

  factory GroupSummary.fromJson(Json j) => GroupSummary(
        id: readString(j, 'id'),
        name: readString(j, 'name'),
        category: readEnum(j, 'category', StokvelCategory.values, StokvelCategory.custom),
        area: readString(j, 'area'),
        myRole: readEnum(j, 'myRole', MemberRole.values, MemberRole.member),
        myStatus: readEnum(j, 'myStatus', MemberStatus.values, MemberStatus.pending),
        contributionCents: readInt(j, 'contributionCents'),
        frequency: readEnum(j, 'frequency', ContributionFrequency.values, ContributionFrequency.monthly),
        memberCount: readInt(j, 'memberCount'),
        memberLimit: readInt(j, 'memberLimit'),
      );
}

/// Which ledger a record belongs to. ZAR and testnet records never mix.
enum Ledger { verifiedZar, pendingZar }

enum TransactionKind { contribution, loanRepayment, payout, transfer, withdrawal, adjustment, loanDisbursement }

enum TransactionStatus { confirmed, pendingCheck, paidOut, rejected, waitingToSend }

class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.amountCents,
    required this.at,
    required this.reference,
    required this.status,
    required this.ledger,
  });

  final String id;
  final TransactionKind kind;
  final String title;
  final String subtitle;

  /// Positive = money into the vault, negative = money out.
  final int amountCents;
  final DateTime at;
  final String reference;
  final TransactionStatus status;
  final Ledger ledger;

  bool get isIncoming => amountCents >= 0;

  factory TransactionRecord.fromJson(Json j) => TransactionRecord(
        id: readString(j, 'id'),
        kind: readEnum(j, 'kind', TransactionKind.values, TransactionKind.adjustment),
        title: readString(j, 'title'),
        subtitle: readString(j, 'subtitle'),
        amountCents: readInt(j, 'amountCents'),
        at: readDate(j, 'at'),
        reference: readString(j, 'reference'),
        status: readEnum(j, 'status', TransactionStatus.values, TransactionStatus.pendingCheck),
        ledger: readEnum(j, 'ledger', Ledger.values, Ledger.pendingZar),
      );
}

/// Avalanche Fuji testnet transaction. Amounts are TEST tokens, never rand.
class TestnetTransaction {
  const TestnetTransaction({
    required this.hash,
    required this.amountTest,
    required this.description,
    required this.chainId,
    required this.networkName,
    required this.from,
    required this.to,
    required this.block,
    required this.confirmations,
    required this.at,
    required this.reference,
    required this.confirmed,
    required this.explorerUrl,
  });

  final String hash;
  final double amountTest;
  final String description;
  final int chainId;
  final String networkName;
  final String from;
  final String to;
  final int block;
  final int confirmations;
  final DateTime at;
  final String reference;
  final bool confirmed;
  final String explorerUrl;

  factory TestnetTransaction.fromJson(Json j) => TestnetTransaction(
        hash: readString(j, 'hash'),
        amountTest: readDouble(j, 'amountTest'),
        description: readString(j, 'description'),
        chainId: readInt(j, 'chainId', 43113),
        networkName: readString(j, 'networkName', 'Avalanche Fuji'),
        from: readString(j, 'from'),
        to: readString(j, 'to'),
        block: readInt(j, 'block'),
        confirmations: readInt(j, 'confirmations'),
        at: readDate(j, 'at'),
        reference: readString(j, 'reference'),
        confirmed: readBool(j, 'confirmed'),
        explorerUrl: readString(j, 'explorerUrl'),
      );
}
