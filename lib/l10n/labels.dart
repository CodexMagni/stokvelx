import '../core/network/api_exception.dart';
import '../features/governance/domain/governance_repository.dart';
import '../shared/domain/models.dart';
import 'gen/app_localizations.dart';

/// Localised names for domain enums and errors.
extension SxLabels on AppLocalizations {
  String role(MemberRole r) => switch (r) {
        MemberRole.administrator => roleAdministrator,
        MemberRole.treasurer => roleTreasurer,
        MemberRole.chairperson => roleChairperson,
        MemberRole.secretary => roleSecretary,
        MemberRole.member => roleMember,
      };

  String category(StokvelCategory c) => switch (c) {
        StokvelCategory.grocery => categoryGrocery,
        StokvelCategory.burial => categoryBurial,
        StokvelCategory.savings => categorySavings,
        StokvelCategory.investment => categoryInvestment,
        StokvelCategory.rotational => categoryRotational,
        StokvelCategory.schoolFees => categorySchoolFees,
        StokvelCategory.property => categoryProperty,
        StokvelCategory.holiday => categoryHoliday,
        StokvelCategory.emergency => categoryEmergency,
        StokvelCategory.custom => categoryCustom,
      };

  String frequency(ContributionFrequency f) => switch (f) {
        ContributionFrequency.weekly => frequencyWeekly,
        ContributionFrequency.fortnightly => frequencyFortnightly,
        ContributionFrequency.monthly => frequencyMonthly,
        ContributionFrequency.custom => frequencyCustom,
      };

  String txStatus(TransactionStatus s) => switch (s) {
        TransactionStatus.confirmed => statusConfirmed,
        TransactionStatus.pendingCheck => statusPendingCheck,
        TransactionStatus.paidOut => statusPaidOut,
        TransactionStatus.rejected => statusRejected,
        TransactionStatus.waitingToSend => statusWaitingToSend,
      };

  String memberStatus(MemberStatus s, {int missed = 0}) => switch (s) {
        MemberStatus.active => memberActive,
        MemberStatus.pending => memberPending,
        MemberStatus.atRisk => memberAtRisk(missed),
        MemberStatus.suspended => memberSuspended,
        MemberStatus.resigned => memberResigned,
        MemberStatus.removed => memberRemoved,
      };

  String proposalType(ProposalType t) => switch (t) {
        ProposalType.payout => proposalTypePayout,
        ProposalType.contributionChange => proposalTypeContribution,
        ProposalType.ruleChange => proposalTypeRules,
        ProposalType.investment => proposalTypeInvestment,
        ProposalType.loanPolicy => proposalTypeLoanPolicy,
        ProposalType.expenditure => proposalTypeExpenditure,
      };

  String signoff(SignoffStatus s) => switch (s) {
        SignoffStatus.waitingForVote => signoffWaitingForVote,
        SignoffStatus.pending => signoffPending,
        SignoffStatus.approved => signoffApproved,
        SignoffStatus.rejected => signoffRejected,
      };

  String voteChoice(VoteChoice c) => switch (c) {
        VoteChoice.approve => voteApprove,
        VoteChoice.reject => voteReject,
        VoteChoice.abstain => voteAbstain,
      };

  /// Short "2 d 6 h" / "3 h 42 min" / "12 min" style duration.
  String shortDuration(Duration d) {
    if (d.isNegative) return durationMinutes(0);
    if (d.inDays >= 1) return durationDaysHours(d.inDays, d.inHours % 24);
    if (d.inHours >= 1) return durationHoursMinutes(d.inHours, d.inMinutes % 60);
    return durationMinutes(d.inMinutes);
  }

  /// Maps any failure to a message a member can act on.
  String errorMessage(Object error) {
    if (error is ApiException) {
      return switch (error.kind) {
        ApiErrorKind.network => errorNetwork,
        ApiErrorKind.unauthorized => errorSessionExpired,
        ApiErrorKind.forbidden => errorForbidden,
        ApiErrorKind.notFound => errorNotFound,
        ApiErrorKind.validation => error.message ?? errorValidation,
        ApiErrorKind.conflict => error.message ?? errorConflict,
        ApiErrorKind.tooManyRequests => errorTooMany,
        ApiErrorKind.server => errorServer,
        ApiErrorKind.unknown => errorUnknown,
      };
    }
    return errorUnknown;
  }
}
