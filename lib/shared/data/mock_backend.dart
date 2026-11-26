import 'dart:math';

import '../../core/network/api_exception.dart';
import '../../features/community/domain/community_repository.dart';
import '../../features/governance/domain/governance_repository.dart';
import '../../features/home/domain/home_repository.dart';
import '../domain/models.dart';

/// In-memory stand-in for the StokvelX API, used when USE_MOCK_API=true.
/// It keeps state for the session so actions (votes, contributions,
/// reactions) are reflected across screens. Sample data only.
class MockBackend {
  MockBackend._();
  static final MockBackend instance = MockBackend._();

  /// Simulated network latency so loading states are visible.
  static const latency = Duration(milliseconds: 450);

  Future<void> delay() => Future<void>.delayed(latency);

  final DateTime _now = DateTime.now();
  DateTime get now => _now;

  final Set<String> _seenIdempotencyKeys = {};
  final Map<String, Object> _idempotentResults = {};

  /// Returns the stored result for a repeated key instead of applying twice.
  T idempotent<T extends Object>(String key, T Function() create) {
    if (_seenIdempotencyKeys.contains(key)) return _idempotentResults[key]! as T;
    final r = create();
    _seenIdempotencyKeys.add(key);
    _idempotentResults[key] = r;
    return r;
  }

  void requireAdmin(GroupSummary g) {
    if (!g.isAdmin) throw const ApiException(ApiErrorKind.forbidden);
  }

  // ---------- user & groups ----------
  final UserProfile user = const UserProfile(
    id: 'u_thabo',
    fullName: 'Thabo Mokoena',
    phone: '+27824567890',
    idVerified: true,
  );

  final List<GroupSummary> groups = const [
    GroupSummary(
      id: 'g_ubuntu',
      name: 'Ubuntu Savings Circle',
      category: StokvelCategory.savings,
      area: 'Soweto',
      myRole: MemberRole.administrator,
      myStatus: MemberStatus.active,
      contributionCents: 50000,
      frequency: ContributionFrequency.monthly,
      memberCount: 18,
      memberLimit: 25,
    ),
    GroupSummary(
      id: 'g_kasi',
      name: 'Kasi Grocery Club',
      category: StokvelCategory.grocery,
      area: 'Orlando East',
      myRole: MemberRole.member,
      myStatus: MemberStatus.active,
      contributionCents: 35000,
      frequency: ContributionFrequency.monthly,
      memberCount: 12,
      memberLimit: 15,
    ),
  ];

  GroupSummary group(String id) =>
      groups.firstWhere((g) => g.id == id, orElse: () => throw const ApiException(ApiErrorKind.notFound));

  // ---------- join code (5-hour rotation) ----------
  String joinCode = '48217';
  late DateTime joinCodeIssuedAt = _now.subtract(const Duration(hours: 1, minutes: 17, seconds: 42));
  DateTime get joinCodeExpiresAt => joinCodeIssuedAt.add(const Duration(hours: 5));

  void rotateJoinCode() {
    final r = Random.secure();
    var next = joinCode;
    while (next == joinCode) {
      next = (10000 + r.nextInt(90000)).toString();
    }
    joinCode = next;
    joinCodeIssuedAt = DateTime.now();
  }

  // ---------- money ----------
  int groupBalanceCents = 18425000;
  int myContributionsCents = 1250000;
  final int goalCents = 25000000;
  late final DateTime goalDate = DateTime(_now.year, 12, 31);
  double testnetBalance = 1240;

  late final List<TransactionRecord> transactions = [
    TransactionRecord(
      id: 't1',
      kind: TransactionKind.contribution,
      title: 'Monthly contribution',
      subtitle: 'Thabo Mokoena · EFT',
      amountCents: 50000,
      at: _todayAt(9, 14),
      reference: 'SVX-UBU-TM-0412',
      status: TransactionStatus.confirmed,
      ledger: Ledger.verifiedZar,
    ),
    TransactionRecord(
      id: 't2',
      kind: TransactionKind.loanRepayment,
      title: 'Loan repayment',
      subtitle: 'Lerato Ndlovu · PayShap',
      amountCents: 175000,
      at: _todayAt(8, 2),
      reference: 'SVX-LN-LR-0098',
      status: TransactionStatus.pendingCheck,
      ledger: Ledger.pendingZar,
    ),
    TransactionRecord(
      id: 't3',
      kind: TransactionKind.payout,
      title: 'Rotation payout',
      subtitle: 'To Sipho Dlamini',
      amountCents: -900000,
      at: _daysAgoAt(1, 16, 40),
      reference: 'SVX-PO-SD-0021',
      status: TransactionStatus.paidOut,
      ledger: Ledger.verifiedZar,
    ),
    TransactionRecord(
      id: 't4',
      kind: TransactionKind.adjustment,
      title: 'Admin adjustment',
      subtitle: 'Bank fee recorded by treasurer',
      amountCents: -1250,
      at: _daysAgoAt(1, 11, 5),
      reference: 'SVX-ADJ-0007',
      status: TransactionStatus.confirmed,
      ledger: Ledger.verifiedZar,
    ),
    TransactionRecord(
      id: 't5',
      kind: TransactionKind.contribution,
      title: 'Naledi Khumalo',
      subtitle: 'Contribution · PayShap',
      amountCents: 50000,
      at: _daysAgoAt(2, 10, 30),
      reference: 'SVX-UBU-NK-0405',
      status: TransactionStatus.confirmed,
      ledger: Ledger.verifiedZar,
    ),
    TransactionRecord(
      id: 't6',
      kind: TransactionKind.contribution,
      title: 'Bongani Mthembu',
      subtitle: 'Contribution · EFT · proof uploaded',
      amountCents: 50000,
      at: _daysAgoAt(2, 18, 12),
      reference: 'SVX-UBU-BM-0377',
      status: TransactionStatus.pendingCheck,
      ledger: Ledger.pendingZar,
    ),
    TransactionRecord(
      id: 't7',
      kind: TransactionKind.contribution,
      title: 'Zanele Khoza',
      subtitle: 'Joining fee · EFT',
      amountCents: 50000,
      at: _daysAgoAt(3, 9, 0),
      reference: 'SVX-UBU-ZK-0001',
      status: TransactionStatus.pendingCheck,
      ledger: Ledger.pendingZar,
    ),
  ];

  DateTime _todayAt(int h, int m) => DateTime(_now.year, _now.month, _now.day, h, m);
  DateTime _daysAgoAt(int d, int h, int m) => DateTime(_now.year, _now.month, _now.day - d, h, m);

  DateTime get nextDueDate {
    final last = DateTime(_now.year, _now.month + 1, 0);
    return last.day - _now.day >= 1 ? last : DateTime(_now.year, _now.month + 2, 0);
  }

  // ---------- community pulse ----------
  late List<PulseItem> pulse = [
    const PulseItem(
      id: 'p1',
      kind: PulseKind.milestone,
      title: 'R180,000 milestone reached',
      subtitle: 'Two months ahead of plan · 2 h ago',
      reactions: 24,
      reactedByMe: false,
      canReact: true,
    ),
    PulseItem(
      id: 'p2',
      kind: PulseKind.deadline,
      title: 'Contribution due soon',
      subtitle: 'R500.00 · due ${nextDueDate.day}/${nextDueDate.month}/${nextDueDate.year}',
      reactions: 0,
      reactedByMe: false,
      canReact: false,
    ),
    const PulseItem(
      id: 'p3',
      kind: PulseKind.newMember,
      title: 'Zanele Khoza applied to join',
      subtitle: 'Waiting for administrator approval',
      reactions: 6,
      reactedByMe: true,
      canReact: true,
    ),
  ];

  // ---------- members ----------
  final List<Member> members = const [
    Member(id: 'm1', fullName: 'Thabo Mokoena', role: MemberRole.administrator, status: MemberStatus.active, consistencyPercent: 100, missedContributions: 0, contributedCents: 1250000, isMe: true),
    Member(id: 'm2', fullName: 'Naledi Khumalo', role: MemberRole.treasurer, status: MemberStatus.active, consistencyPercent: 100, missedContributions: 0, contributedCents: 1250000, isMe: false),
    Member(id: 'm3', fullName: 'Sipho Dlamini', role: MemberRole.chairperson, status: MemberStatus.active, consistencyPercent: 92, missedContributions: 0, contributedCents: 1150000, isMe: false),
    Member(id: 'm4', fullName: 'Lerato Ndlovu', role: MemberRole.secretary, status: MemberStatus.active, consistencyPercent: 96, missedContributions: 0, contributedCents: 1200000, isMe: false),
    Member(id: 'm5', fullName: 'Bongani Mthembu', role: MemberRole.member, status: MemberStatus.atRisk, consistencyPercent: 58, missedContributions: 2, contributedCents: 400000, isMe: false),
    Member(id: 'm6', fullName: 'Zanele Khoza', role: MemberRole.member, status: MemberStatus.pending, consistencyPercent: 0, missedContributions: 0, contributedCents: 0, isMe: false),
  ];

  late Meeting meeting = Meeting(
    id: 'mt1',
    title: 'Year-end meeting',
    startsAt: DateTime(_now.year, 12, 5, 10),
    venue: 'Community hall, Orlando East',
    hasVideo: true,
    attending: null,
  );

  // ---------- governance ----------
  late Proposal proposal = Proposal(
    id: 'pr_dec_grocery',
    type: ProposalType.payout,
    title: 'Approve the December grocery payout of R42,000.00',
    description:
        "Bulk grocery order from the group's approved supplier, split equally between 18 members for collection on 12 December.",
    proposerName: 'Sipho Dlamini',
    proposerRole: MemberRole.chairperson,
    createdAt: _now.subtract(const Duration(days: 2)),
    closesAt: _now.add(const Duration(days: 2, hours: 6)),
    eligibleVoters: 18,
    approve: 7,
    reject: 3,
    abstain: 2,
    ruleText: 'Needs 60% approval of votes cast and at least 12 voters (constitution v3, clause 8.2).',
    status: ProposalStatus.open,
    myVote: null,
    signoffs: const [
      Signoff(name: 'Thabo Mokoena', role: MemberRole.administrator, status: SignoffStatus.waitingForVote),
      Signoff(name: 'Naledi Khumalo', role: MemberRole.treasurer, status: SignoffStatus.waitingForVote),
    ],
  );

  late final List<DecisionSummary> decisions = [
    DecisionSummary(id: 'd1', title: 'Raise contribution to R500', passed: true, approvalPercent: 82, closedAt: _now.subtract(const Duration(days: 43))),
    DecisionSummary(id: 'd2', title: 'Allow loans up to R30,000', passed: false, approvalPercent: 35, closedAt: _now.subtract(const Duration(days: 85))),
  ];

  // ---------- testnet ----------
  late final TestnetTransaction testnetTx = TestnetTransaction(
    hash: '0x7f3a9b2c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f7a8b9c0d1e2f3ac91e',
    amountTest: 500,
    description: 'Vault deposit · Fuji faucet top-up',
    chainId: 43113,
    networkName: 'Avalanche Fuji',
    from: '0x41De8a7c3b2e1f0d9c8b7a6f5e4d3c2b1a0909aB',
    to: '0x9C2e5d4c3b2a1f0e9d8c7b6a5f4e3d2c1b0a77F0',
    block: 38214507,
    confirmations: 12,
    at: _now.subtract(const Duration(minutes: 5)),
    reference: 'SVX-CHN-0003',
    confirmed: true,
    explorerUrl: 'https://testnet.snowtrace.io/tx/0x7f3a9b2c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f7a8b9c0d1e2f3ac91e',
  );
}
