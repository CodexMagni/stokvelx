import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/formatting/dates.dart';
import '../../../core/router/app_router.dart';
import '../../../core/state/group_context.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sx_avatar.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_card.dart';
import '../../../core/widgets/sx_chip_group.dart';
import '../../../core/widgets/sx_icon_button.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_pill.dart';
import '../../../core/widgets/sx_progress_bar.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../core/widgets/sx_section_header.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/domain/models.dart';
import '../domain/community_repository.dart';

final communityOverviewProvider = FutureProvider.autoDispose<CommunityOverview?>((ref) async {
  final g = await ref.watch(currentGroupProvider.future);
  if (g == null) return null;
  return ref.watch(communityRepositoryProvider).overview(g.id);
});

enum MemberFilter { all, active, atRisk, pending }

final memberFilterProvider = StateProvider.autoDispose<MemberFilter>((ref) => MemberFilter.all);

class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final overview = ref.watch(communityOverviewProvider);
    final group = ref.watch(currentGroupProvider).valueOrNull;
    return SxScreen(
      withNav: true,
      onRefresh: () async {
        ref.invalidate(communityOverviewProvider);
        await ref.read(communityOverviewProvider.future);
      },
      children: [
        Row(children: [
          Expanded(child: Semantics(header: true, child: Text(l.navCommunity, style: AppText.screenTitle))),
          SxIconButton(icon: SxIcons.search, size: 44, semanticLabel: l.searchMembers, onTap: () => showSxSnack(context, l.featureComingNext(l.searchMembers))),
        ]),
        SxAsync<CommunityOverview?>(
          value: overview,
          onRetry: () => ref.invalidate(communityOverviewProvider),
          data: (o) => o == null || group == null ? SxEmptyView(message: l.noGroupYet) : _Body(overview: o, group: group),
        ),
      ],
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.overview, required this.group});

  final CommunityOverview overview;
  final GroupSummary group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final filter = ref.watch(memberFilterProvider);
    final members = overview.members;
    int count(MemberStatus s) => members.where((m) => m.status == s).length;
    final filtered = switch (filter) {
      MemberFilter.all => members,
      MemberFilter.active => members.where((m) => m.status == MemberStatus.active).toList(),
      MemberFilter.atRisk => members.where((m) => m.status == MemberStatus.atRisk).toList(),
      MemberFilter.pending => members.where((m) => m.status == MemberStatus.pending).toList(),
    };
    final atRisk = members.where((m) => m.status == MemberStatus.atRisk).toList();
    final vote = overview.voteTeaser;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 82,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _StripItem(
                label: l.invite,
                onTap: () => context.go(Routes.vault),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.ghostBorder, width: 1.5)),
                  child: const Icon(SxIcons.add, color: AppColors.lime),
                ),
              ),
              for (final m in members.where((m) => m.status != MemberStatus.pending))
                _StripItem(label: m.firstName, child: SxAvatar(name: m.fullName, size: 52, ring: m.isMe)),
            ],
          ),
        ),
        if (vote != null) ...[
          const SizedBox(height: AppSpacing.section),
          SxLinkCard(
            icon: SxIcons.vote,
            gradient: AppColors.violetGradient,
            title: l.votesNeedYou(vote.count),
            subtitle: l.voteClosesIn(vote.title, l.shortDuration(vote.closesAt.difference(DateTime.now()))),
            onTap: () => context.push(Routes.governance(vote.proposalId)),
          ),
        ],
        const SizedBox(height: AppSpacing.section),
        SxSectionHeader(title: l.members),
        const SizedBox(height: 10),
        SxChipGroup<MemberFilter>(
          options: MemberFilter.values,
          selected: filter,
          equalWidth: false,
          semanticLabel: l.filterMembers,
          labelOf: (f) => switch (f) {
            MemberFilter.all => l.filterAll(members.length),
            MemberFilter.active => l.filterActive(count(MemberStatus.active)),
            MemberFilter.atRisk => l.filterAtRisk(count(MemberStatus.atRisk)),
            MemberFilter.pending => l.filterPending(count(MemberStatus.pending)),
          },
          onChanged: (f) => ref.read(memberFilterProvider.notifier).state = f,
        ),
        if (filtered.isEmpty) SxEmptyView(message: l.noMembersInFilter) else for (final m in filtered) _MemberRow(member: m),
        for (final m in atRisk) ...[
          const SizedBox(height: AppSpacing.section),
          _AtRiskCard(member: m, group: group),
        ],
        if (overview.nextMeeting != null) ...[
          const SizedBox(height: AppSpacing.section),
          SxSectionHeader(title: l.nextMeeting),
          const SizedBox(height: 12),
          _MeetingCard(meeting: overview.nextMeeting!, groupId: group.id),
        ],
        const SizedBox(height: AppSpacing.section),
        SxLinkCard(
          icon: SxIcons.globe,
          title: l.discoverPublicStokvels,
          subtitle: l.discoverSubtitle,
          onTap: () => showSxSnack(context, l.featureComingNext(l.discoverPublicStokvels)),
        ),
      ],
    );
  }
}

class _StripItem extends StatelessWidget {
  const _StripItem({required this.label, required this.child, this.onTap});

  final String label;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Column(children: [
            child,
            const SizedBox(height: 6),
            Text(label, style: AppText.small.copyWith(color: AppColors.softText)),
          ]),
        ),
      );
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (tone, barColor) = switch (member.status) {
      MemberStatus.active => (SxTone.success, AppColors.emerald),
      MemberStatus.atRisk => (SxTone.warning, AppColors.amber),
      MemberStatus.pending => (SxTone.info, AppColors.muted),
      MemberStatus.suspended || MemberStatus.removed => (SxTone.danger, AppColors.rose),
      MemberStatus.resigned => (SxTone.neutral, AppColors.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
      child: Row(
        children: [
          SxAvatar(name: member.fullName, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(member.fullName, style: AppText.bodyStrong, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  SxPill(label: l.memberStatus(member.status, missed: member.missedContributions), tone: tone),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  SizedBox(width: 96, child: Text(l.role(member.role), style: AppText.small)),
                  Expanded(child: SxProgressBar(value: member.consistencyPercent / 100, color: barColor, height: 6, semanticsLabel: l.paymentConsistency)),
                  SizedBox(width: 40, child: Text('${member.consistencyPercent}%', textAlign: TextAlign.right, style: AppText.small)),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AtRiskCard extends ConsumerStatefulWidget {
  const _AtRiskCard({required this.member, required this.group});

  final Member member;
  final GroupSummary group;

  @override
  ConsumerState<_AtRiskCard> createState() => _AtRiskCardState();
}

class _AtRiskCardState extends ConsumerState<_AtRiskCard> {
  bool _reminding = false;
  bool _offering = false;

  Future<void> _run(Future<void> Function() action, void Function(bool) setBusy, String success) async {
    setBusy(true);
    try {
      await action();
      if (mounted) showSxSnack(context, success);
    } catch (e) {
      if (mounted) showSxSnack(context, context.l10n.errorMessage(e), error: true);
    } finally {
      if (mounted) setBusy(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final m = widget.member;
    final repo = ref.read(communityRepositoryProvider);
    return SxCard(
      borderColor: AppColors.amber.withValues(alpha: 0.3),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(SxIcons.warning, color: AppColors.amber, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.missedContributionsTitle(m.firstName, m.missedContributions), style: AppText.cardTitle.copyWith(fontSize: 14.5)),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: '${l.atRiskExplainer} '),
                      TextSpan(text: l.capitalStaysTheirs(m.firstName)),
                      const TextSpan(text: ' '),
                      WidgetSpan(alignment: PlaceholderAlignment.baseline, baseline: TextBaseline.alphabetic, child: MoneyText(m.contributedCents, style: AppText.caption.copyWith(color: AppColors.softText, fontWeight: FontWeight.w700))),
                    ]),
                    style: AppText.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
        // Admins and treasurers only; the backend checks the role too.
        if (widget.group.canManageMembers)
          Row(children: [
            Expanded(
              child: SxButton(
                label: l.offerPaymentPlan,
                variant: SxButtonVariant.dark,
                compact: true,
                isLoading: _offering,
                onPressed: () => _run(() => repo.offerPaymentPlan(widget.group.id, m.id), (v) => setState(() => _offering = v), l.paymentPlanOffered),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SxButton(
                label: l.sendReminder,
                icon: SxIcons.chat,
                variant: SxButtonVariant.dark,
                compact: true,
                isLoading: _reminding,
                onPressed: () => _run(() => repo.sendReminder(widget.group.id, m.id), (v) => setState(() => _reminding = v), l.reminderSent),
              ),
            ),
          ]),
      ],
    );
  }
}

class _MeetingCard extends ConsumerStatefulWidget {
  const _MeetingCard({required this.meeting, required this.groupId});

  final Meeting meeting;
  final String groupId;

  @override
  ConsumerState<_MeetingCard> createState() => _MeetingCardState();
}

class _MeetingCardState extends ConsumerState<_MeetingCard> {
  late Meeting _meeting = widget.meeting;
  bool _busy = false;

  Future<void> _rsvp() async {
    setState(() => _busy = true);
    try {
      final m = await ref.read(communityRepositoryProvider).rsvp(widget.groupId, _meeting.id, attending: _meeting.attending != true);
      if (mounted) setState(() => _meeting = m);
    } catch (e) {
      if (mounted) showSxSnack(context, context.l10n.errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final m = _meeting;
    return SxCard(
      children: [
        Row(children: [
          Container(
            width: 54,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(AppRadius.smallTile)),
            child: Column(children: [
              Text(SxDates.monthShortUpper(m.startsAt), style: AppText.pill.copyWith(color: AppColors.lime, fontWeight: FontWeight.w700)),
              Text(SxDates.dayNumber(m.startsAt), style: AppText.displayAmount(22)),
            ]),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(m.title, style: AppText.cardTitle),
              const SizedBox(height: 3),
              Text(
                m.hasVideo ? l.meetingWhereWithVideo(SxDates.time(m.startsAt), m.venue) : l.meetingWhere(SxDates.time(m.startsAt), m.venue),
                style: AppText.caption,
              ),
            ]),
          ),
        ]),
        Row(children: [
          Expanded(
            child: SxButton(
              label: m.attending == true ? l.attendingConfirmed : l.illAttend,
              icon: m.attending == true ? SxIcons.check : null,
              variant: m.attending == true ? SxButtonVariant.dark : SxButtonVariant.lime,
              compact: true,
              isLoading: _busy,
              onPressed: _rsvp,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SxButton(
              label: l.viewAgenda,
              variant: SxButtonVariant.dark,
              compact: true,
              onPressed: () => showSxSnack(context, l.featureComingNext(l.viewAgenda)),
            ),
          ),
        ]),
      ],
    );
  }
}
