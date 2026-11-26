import '../../../shared/domain/json.dart';
import '../../../shared/domain/models.dart';

enum VoteChoice { approve, reject, abstain }

enum ProposalType { payout, contributionChange, ruleChange, investment, loanPolicy, expenditure }

enum ProposalStatus { open, passed, rejected, expired }

enum SignoffStatus { waitingForVote, pending, approved, rejected }

class Signoff {
  const Signoff({required this.name, required this.role, required this.status});

  final String name;
  final MemberRole role;
  final SignoffStatus status;

  factory Signoff.fromJson(Json j) => Signoff(
        name: readString(j, 'name'),
        role: readEnum(j, 'role', MemberRole.values, MemberRole.member),
        status: readEnum(j, 'status', SignoffStatus.values, SignoffStatus.waitingForVote),
      );
}

class Proposal {
  const Proposal({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.proposerName,
    required this.proposerRole,
    required this.createdAt,
    required this.closesAt,
    required this.eligibleVoters,
    required this.approve,
    required this.reject,
    required this.abstain,
    required this.ruleText,
    required this.status,
    required this.myVote,
    required this.signoffs,
  });

  final String id;
  final ProposalType type;
  final String title;
  final String description;
  final String proposerName;
  final MemberRole proposerRole;
  final DateTime createdAt;
  final DateTime closesAt;
  final int eligibleVoters;
  final int approve;
  final int reject;
  final int abstain;

  /// The constitution rule that decides the outcome, as written by the backend.
  final String ruleText;
  final ProposalStatus status;
  final VoteChoice? myVote;
  final List<Signoff> signoffs;

  int get votesCast => approve + reject + abstain;

  /// Share of approve among approve + reject (abstentions don't count).
  double get approvalShare => (approve + reject) == 0 ? 0 : approve / (approve + reject);

  factory Proposal.fromJson(Json j) => Proposal(
        id: readString(j, 'id'),
        type: readEnum(j, 'type', ProposalType.values, ProposalType.ruleChange),
        title: readString(j, 'title'),
        description: readString(j, 'description'),
        proposerName: readString(j, 'proposerName'),
        proposerRole: readEnum(j, 'proposerRole', MemberRole.values, MemberRole.member),
        createdAt: readDate(j, 'createdAt'),
        closesAt: readDate(j, 'closesAt'),
        eligibleVoters: readInt(j, 'eligibleVoters'),
        approve: readInt(j, 'approve'),
        reject: readInt(j, 'reject'),
        abstain: readInt(j, 'abstain'),
        ruleText: readString(j, 'ruleText'),
        status: readEnum(j, 'status', ProposalStatus.values, ProposalStatus.open),
        myVote: j['myVote'] == null ? null : readEnum(j, 'myVote', VoteChoice.values, VoteChoice.abstain),
        signoffs: readList(j, 'signoffs').map(Signoff.fromJson).toList(),
      );
}

class DecisionSummary {
  const DecisionSummary({required this.id, required this.title, required this.passed, required this.approvalPercent, required this.closedAt});

  final String id;
  final String title;
  final bool passed;
  final int approvalPercent;
  final DateTime closedAt;

  factory DecisionSummary.fromJson(Json j) => DecisionSummary(
        id: readString(j, 'id'),
        title: readString(j, 'title'),
        passed: readBool(j, 'passed'),
        approvalPercent: readInt(j, 'approvalPercent'),
        closedAt: readDate(j, 'closedAt'),
      );
}

abstract interface class GovernanceRepository {
  Future<Proposal> proposal(String proposalId);

  Future<Proposal> vote(String proposalId, VoteChoice choice, {required String idempotencyKey});

  Future<List<DecisionSummary>> recentDecisions(String groupId);
}
