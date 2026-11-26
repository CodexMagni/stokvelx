import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/formatting/dates.dart';
import '../../../core/network/idempotency.dart';
import '../../../core/state/group_context.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/sx_avatar.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_card.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_pill.dart';
import '../../../core/widgets/sx_progress_bar.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../core/widgets/sx_section_header.dart';
import '../../../core/widgets/sx_top_bar.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../community/presentation/community_screen.dart';
import '../domain/governance_repository.dart';

final proposalProvider = FutureProvider.autoDispose.family<Proposal, String>(
  (ref, id) => ref.watch(governanceRepositoryProvider).proposal(id),
);

final recentDecisionsProvider = FutureProvider.autoDispose<List<DecisionSummary>>((ref) async {
  final g = await ref.watch(currentGroupProvider.future);
  if (g == null) return const [];
  return ref.watch(governanceRepositoryProvider).recentDecisions(g.id);
});

class GovernanceScreen extends ConsumerWidget {
  const GovernanceScreen({super.key, required this.proposalId});

  final String proposalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final proposal = ref.watch(proposalProvider(proposalId));
    return SxScreen(
      onRefresh: () async {
        ref.invalidate(proposalProvider(proposalId));
        await ref.read(proposalProvider(proposalId).future);
      },
      children: [
        SxTopBar(title: l.voteTitle, backLabel: l.back),
        SxAsync<Proposal>(
          value: proposal,
          onRetry: () => ref.invalidate(proposalProvider(proposalId)),
          data: (p) => _ProposalBody(proposal: p),
        ),
      ],
    );
  }
}

class _ProposalBody extends ConsumerStatefulWidget {
  const _ProposalBody({required this.proposal});

  final Proposal proposal;

  @override
  ConsumerState<_ProposalBody> createState() => _ProposalBodyState();
}

class _ProposalBodyState extends ConsumerState<_ProposalBody> {
  VoteChoice? _submitting;
  final String _key = newIdempotencyKey();

  Future<void> _vote(VoteChoice choice) async {
    final l = context.l10n;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.confirmVoteTitle(l.voteChoice(choice)), style: AppText.sectionTitle),
              const SizedBox(height: 8),
              Text(l.confirmVoteBody, style: AppText.bodySmall),
              const SizedBox(height: 20),
              SxButton(label: l.confirmVote(l.voteChoice(choice)), onPressed: () => Navigator.pop(ctx, true)),
              const SizedBox(height: 10),
              SxButton(label: l.cancel, variant: SxButtonVariant.ghost, onPressed: () => Navigator.pop(ctx, false)),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _submitting = choice);
    try {
      await ref.read(governanceRepositoryProvider).vote(widget.proposal.id, choice, idempotencyKey: _key);
      HapticFeedback.lightImpact();
      ref
        ..invalidate(proposalProvider(widget.proposal.id))
        ..invalidate(communityOverviewProvider);
      if (mounted) showSxSnack(context, l.voteRecorded);
    } catch (e) {
      if (mounted) showSxSnack(context, l.errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _submitting = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = widget.proposal;
    final closesIn = p.closesAt.difference(DateTime.now());
    final cast = p.votesCast;
    int pct(int n) => cast == 0 ? 0 : (n * 100 / cast).round();
    final open = p.status == ProposalStatus.open && !closesIn.isNegative;
    final decisions = ref.watch(recentDecisionsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SxCard(
          padding: const EdgeInsets.all(18),
          gap: 14,
          children: [
            Wrap(spacing: 8, runSpacing: 6, children: [
              SxPill(label: l.proposalType(p.type), tone: SxTone.info),
              SxPill(label: open ? l.closesIn(l.shortDuration(closesIn)) : l.votingClosed, tone: open ? SxTone.warning : SxTone.neutral),
            ]),
            Semantics(header: true, child: Text(p.title, style: AppText.headline(21).copyWith(height: 1.25))),
            Text(p.description, style: AppText.bodySmall.copyWith(height: 1.55)),
            Row(children: [
              SxAvatar(name: p.proposerName, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l.proposedBy(p.proposerName, l.role(p.proposerRole), SxDates.dayMonth(p.createdAt)),
                  style: AppText.caption.copyWith(fontSize: 13),
                ),
              ),
            ]),
          ],
        ),
        const SizedBox(height: AppSpacing.section),
        SxCard(
          children: [
            Row(children: [
              Expanded(child: Text(l.resultsSoFar, style: AppText.label.copyWith(fontWeight: FontWeight.w700))),
              Text(l.votedOfEligible(cast, p.eligibleVoters), style: AppText.caption),
            ]),
            SxSegmentedBar(segments: [
              (p.approve, AppColors.emerald),
              (p.reject, AppColors.rose),
              (p.abstain, AppColors.muted),
              (p.eligibleVoters - cast, AppColors.surface2),
            ]),
            Row(children: [
              _Figure(value: '${pct(p.approve)}%', label: l.approveCount(p.approve), color: AppColors.emerald),
              _Figure(value: '${pct(p.reject)}%', label: l.rejectCount(p.reject), color: AppColors.rose),
              _Figure(value: '${p.abstain}', label: l.abstained, color: AppColors.softText),
            ]),
            Text(p.ruleText, style: AppText.small.copyWith(height: 1.45)),
          ],
        ),
        const SizedBox(height: AppSpacing.section),
        Text(l.yourVote, style: AppText.label.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        if (p.myVote != null)
          SxCard(children: [
            Row(children: [
              const Icon(SxIcons.check, color: AppColors.emerald),
              const SizedBox(width: 10),
              Expanded(child: Text(l.youVoted(l.voteChoice(p.myVote!)), style: AppText.bodyStrong)),
            ]),
          ])
        else ...[
          Row(children: [
            Expanded(child: _VoteButton(choice: VoteChoice.approve, color: AppColors.emerald, icon: SxIcons.check, busy: _submitting, enabled: open, onTap: _vote)),
            const SizedBox(width: 8),
            Expanded(child: _VoteButton(choice: VoteChoice.reject, color: AppColors.rose, icon: SxIcons.close, busy: _submitting, enabled: open, onTap: _vote)),
          ]),
          const SizedBox(height: 8),
          _VoteButton(choice: VoteChoice.abstain, color: AppColors.bodySoft, icon: SxIcons.more, busy: _submitting, enabled: open, onTap: _vote),
        ],
        if (p.signoffs.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.section),
          SxCard(children: [
            Text(l.highValueSignoff, style: AppText.label.copyWith(fontWeight: FontWeight.w700)),
            Text(l.highValueSignoffNote, style: AppText.caption),
            for (final s in p.signoffs)
              Row(children: [
                SxAvatar(name: s.name, size: 36),
                const SizedBox(width: 12),
                Expanded(child: Text('${s.name} · ${l.role(s.role)}', style: AppText.bodySmall.copyWith(color: AppColors.white))),
                SxPill(
                  label: l.signoff(s.status),
                  tone: switch (s.status) {
                    SignoffStatus.approved => SxTone.success,
                    SignoffStatus.rejected => SxTone.danger,
                    SignoffStatus.pending => SxTone.warning,
                    SignoffStatus.waitingForVote => SxTone.neutral,
                  },
                ),
              ]),
          ]),
        ],
        const SizedBox(height: AppSpacing.section),
        SxSectionHeader(title: l.recentDecisions),
        decisions.when(
          loading: () => const Padding(padding: EdgeInsets.only(top: 12), child: SxSkeleton(height: 60)),
          error: (e, _) => SxErrorView(error: e, compact: true, onRetry: () => ref.invalidate(recentDecisionsProvider)),
          data: (list) => list.isEmpty
              ? SxEmptyView(message: l.noDecisionsYet)
              : Column(children: [
                  for (final d in list)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                      child: Row(children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.tint(d.passed ? AppColors.emerald : AppColors.rose)),
                          child: Icon(d.passed ? SxIcons.check : SxIcons.close, size: 20, color: d.passed ? AppColors.emerald : AppColors.rose),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(d.title, style: AppText.bodyStrong),
                            const SizedBox(height: 3),
                            Text(
                              d.passed
                                  ? l.decisionPassed(d.approvalPercent, SxDates.dayMonth(d.closedAt))
                                  : l.decisionRejected(d.approvalPercent, SxDates.dayMonth(d.closedAt)),
                              style: AppText.caption,
                            ),
                          ]),
                        ),
                      ]),
                    ),
                ]),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: AppText.statValue.copyWith(color: color, fontSize: 18)),
          Text(label, style: AppText.caption),
        ]),
      );
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({required this.choice, required this.color, required this.icon, required this.busy, required this.enabled, required this.onTap});

  final VoteChoice choice;
  final Color color;
  final IconData icon;
  final VoteChoice? busy;
  final bool enabled;
  final ValueChanged<VoteChoice> onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final disabled = !enabled || busy != null;
    return Semantics(
      button: true,
      enabled: !disabled,
      label: l.voteChoice(choice),
      excludeSemantics: true,
      child: Opacity(
        opacity: disabled && busy != choice ? 0.5 : 1,
        child: Material(
          color: color.withValues(alpha: 0.1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button), side: BorderSide(color: color.withValues(alpha: 0.33))),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.button),
            onTap: disabled ? null : () => onTap(choice),
            child: SizedBox(
              height: 52,
              child: Center(
                child: busy == choice
                    ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: color))
                    : Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(icon, size: 18, color: color),
                        const SizedBox(width: 6),
                        Text(l.voteChoice(choice), style: AppText.button.copyWith(color: color, fontSize: 14)),
                      ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
