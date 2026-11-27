import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/router/app_router.dart';
import '../../../core/state/group_context.dart';
import '../../../core/state/offline_queue.dart';
import '../../../core/state/privacy.dart';
import '../../../core/state/session_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sx_avatar.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_card.dart';
import '../../../core/widgets/sx_icon_button.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_progress_bar.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../core/widgets/sx_section_header.dart';
import '../../../core/widgets/sx_transaction_tile.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/domain/models.dart';
import '../domain/home_repository.dart';
import 'home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final user = ref.watch(sessionControllerProvider.select((s) => s.user));
    final group = ref.watch(currentGroupProvider).valueOrNull;
    final dashboard = ref.watch(homeDashboardProvider);
    final queued = ref.watch(offlineQueueProvider);

    Future<void> refresh() async {
      await ref.read(offlineQueueProvider.notifier).flush();
      ref.invalidate(myGroupsProvider);
      await ref.read(homeDashboardProvider.future);
    }

    return SxScreen(
      withNav: true,
      onRefresh: refresh,
      children: [
        _Header(name: user?.fullName ?? '', unread: (dashboard.valueOrNull?.unreadNotifications ?? 0) > 0),
        if (group != null) _GroupSelector(group: group),
        if (queued.isNotEmpty)
          SxCard(
            borderColor: AppColors.amber.withValues(alpha: 0.4),
            children: [
              Row(children: [
                const Icon(SxIcons.offline, color: AppColors.amber, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(l.queuedContributions(queued.length), style: AppText.bodySmall)),
                SxLinkButton(label: l.retry, onPressed: () => ref.read(offlineQueueProvider.notifier).flush()),
              ]),
            ],
          ),
        SxAsync<HomeDashboard?>(
          value: dashboard,
          onRetry: () => ref.invalidate(homeDashboardProvider),
          data: (d) => d == null || group == null
              ? Column(
                  children: [
                    SxEmptyView(message: l.noGroupYet, icon: SxIcons.community, actionLabel: l.joinWithCode, onAction: () => context.push(Routes.join)),
                    // Group creation exists in the API; its screen is the next feature.
                    SxButton(label: l.createStokvel, variant: SxButtonVariant.ghost, onPressed: () => showSxSnack(context, l.createStokvelComingNext)),
                  ],
                )
              : _DashboardBody(dashboard: d, group: group),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.unread});

  final String name;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? l.greetingMorning : (hour < 17 ? l.greetingAfternoon : l.greetingEvening);
    return Row(
      children: [
        SxAvatar(name: name.isEmpty ? '?' : name, size: 46, ring: true),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppText.caption.copyWith(fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(greeting, style: AppText.sectionTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        SxIconButton(
          icon: SxIcons.bell,
          badge: unread,
          semanticLabel: unread ? l.notificationsUnread : l.notifications,
          onTap: () => showSxSnack(context, l.notificationsComingNext),
        ),
      ],
    );
  }
}

class _GroupSelector extends ConsumerWidget {
  const _GroupSelector({required this.group});

  final GroupSummary group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        button: true,
        label: l.switchGroup,
        child: Material(
          color: AppColors.surface,
          shape: const StadiumBorder(side: BorderSide(color: AppColors.line)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => _pick(context, ref),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.violetGradient),
                    child: const Icon(SxIcons.community, size: 16, color: AppColors.white),
                  ),
                  const SizedBox(width: 10),
                  Flexible(child: Text(group.name, style: AppText.bodyStrong.copyWith(fontSize: 14), overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 4),
                  const Icon(SxIcons.chevronDown, size: 18, color: AppColors.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final groups = ref.read(myGroupsProvider).valueOrNull ?? const <GroupSummary>[];
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text(l.yourGroups, style: AppText.sectionTitle),
            const SizedBox(height: 8),
            for (final g in groups)
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 56,
                title: Text(g.name, style: AppText.bodyStrong),
                subtitle: Text('${l.category(g.category)} · ${l.role(g.myRole)}', style: AppText.caption),
                trailing: g.id == group.id ? const Icon(SxIcons.check, color: AppColors.lime) : null,
                onTap: () {
                  ref.read(selectedGroupIdProvider.notifier).state = g.id;
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
            SxButton(
              label: l.joinWithCode,
              variant: SxButtonVariant.dark,
              icon: SxIcons.add,
              onPressed: () {
                Navigator.pop(ctx);
                context.push(Routes.join);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.dashboard, required this.group});

  final HomeDashboard dashboard;
  final GroupSummary group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _VaultCard(dashboard: dashboard, group: group),
        const SizedBox(height: AppSpacing.section),
        _TestnetStrip(balance: dashboard.testnetBalance, groupId: group.id),
        const SizedBox(height: AppSpacing.section),
        _QuickActions(group: group),
        const SizedBox(height: AppSpacing.section),
        SxSectionHeader(title: l.recentOperations, actionLabel: l.fullRecords, onAction: () => context.go(Routes.vault)),
        if (dashboard.recent.isEmpty)
          SxEmptyView(message: l.noOperationsYet, actionLabel: l.contribute, onAction: () => context.push(Routes.contribute))
        else
          ..._groupedByDay(context, dashboard.recent),
        const SizedBox(height: AppSpacing.section),
        SxSectionHeader(title: l.communityPulse, actionLabel: l.seeAll, onAction: () => context.go(Routes.community)),
        const SizedBox(height: AppSpacing.md),
        for (final p in dashboard.pulse) ...[
          _PulseCard(item: p, groupId: group.id),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  List<Widget> _groupedByDay(BuildContext context, List<TransactionRecord> records) {
    final l = context.l10n;
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final out = <Widget>[];
    DateTime? currentDay;
    for (final r in records) {
      if (currentDay == null || !SxDates.isSameDay(currentDay, r.at)) {
        currentDay = r.at;
        final label = SxDates.isSameDay(r.at, now)
            ? l.today
            : SxDates.isSameDay(r.at, yesterday)
                ? l.yesterday
                : SxDates.dayMonthYear(r.at);
        out
          ..add(const SizedBox(height: 10))
          ..add(SxOverline(label));
      }
      out.add(SxTransactionTile(record: r));
    }
    return out;
  }
}

class _VaultCard extends ConsumerWidget {
  const _VaultCard({required this.dashboard, required this.group});

  final HomeDashboard dashboard;
  final GroupSummary group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final hidden = ref.watch(hideAmountsProvider);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final white90 = AppColors.white.withValues(alpha: 0.9);
    final pct = (dashboard.goalProgress * 100).round();
    // Extra height keeps the card from clipping at 130% text size.
    return SizedBox(
      height: 284,
      child: Stack(
        children: [
          Positioned(
            left: 34,
            right: 34,
            top: 0,
            child: Container(height: 60, decoration: BoxDecoration(color: AppColors.peekCard, borderRadius: BorderRadius.circular(24))),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 12,
            child: Container(height: 60, decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(24))),
          ),
          Positioned.fill(
            top: 26,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.violetGradient,
                borderRadius: BorderRadius.circular(AppRadius.largeCard),
                boxShadow: [BoxShadow(color: AppColors.violetStart.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 12))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: AppColors.obsidian.withValues(alpha: 0.28), borderRadius: BorderRadius.circular(AppRadius.chip)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(SxIcons.vault, size: 14, color: AppColors.white),
                          const SizedBox(width: 6),
                          Text(l.category(group.category), style: AppText.pill.copyWith(fontSize: 12, color: AppColors.white)),
                        ]),
                      ),
                      const Spacer(),
                      Semantics(
                        button: true,
                        label: hidden ? l.showAmounts : l.hideAmounts,
                        excludeSemantics: true,
                        child: Material(
                          color: AppColors.obsidian.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(AppRadius.smallTile),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppRadius.smallTile),
                            onTap: () => ref.read(hideAmountsProvider.notifier).toggle(),
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(hidden ? SxIcons.eyeOff : SxIcons.eye, size: 20, color: AppColors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(l.totalGroupBalance, style: AppText.bodySmall.copyWith(color: white90, fontSize: 13)),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: reduceMotion
                        ? MoneyText(dashboard.groupBalanceCents, style: AppText.displayAmount(34))
                        : TweenAnimationBuilder<double>(
                            key: ValueKey(dashboard.updatedAt),
                            tween: Tween(begin: 0, end: dashboard.groupBalanceCents.toDouble()),
                            duration: const Duration(milliseconds: 700),
                            curve: Curves.easeOutCubic,
                            builder: (_, v, __) => MoneyText(v.round(), style: AppText.displayAmount(34)),
                          ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: Text(l.yourContributions, style: AppText.bodySmall.copyWith(color: white90, fontSize: 13))),
                      MoneyText(dashboard.myContributionsCents, style: AppText.amount.copyWith(fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SxProgressBar(
                    value: dashboard.goalProgress,
                    color: AppColors.lime,
                    track: AppColors.obsidian.withValues(alpha: 0.3),
                    semanticsLabel: l.goalProgress,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.goalPercent(pct, hidden ? maskedZar : formatZarWhole(dashboard.goalCents)),
                          style: AppText.small.copyWith(color: white90),
                        ),
                      ),
                      if (dashboard.goalDate != null) Text(SxDates.monthYear(dashboard.goalDate!), style: AppText.small.copyWith(color: white90)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fuji TEST balance, deliberately separate from (and never added to) rand.
class _TestnetStrip extends ConsumerWidget {
  const _TestnetStrip({required this.balance, required this.groupId});

  final double balance;
  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Semantics(
      button: true,
      label: '${l.testnetLedger}, ${formatTest(balance)}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.smallTile),
        onTap: () async {
          try {
            final tx = await ref.read(testnetRepositoryProvider).latest(groupId);
            if (!context.mounted) return;
            if (tx == null) {
              showSxSnack(context, l.noTestnetTransactions);
            } else {
              context.push(Routes.receipt(tx.hash));
            }
          } catch (e) {
            if (context.mounted) showSxSnack(context, l.errorMessage(e), error: true);
          }
        },
        child: CustomPaint(
          painter: _DashedBorderPainter(color: AppColors.amber.withValues(alpha: 0.4), radius: AppRadius.smallTile),
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.smallTile)),
            child: Row(
              children: [
                const Icon(SxIcons.link, size: 16, color: AppColors.amber),
                const SizedBox(width: 10),
                Expanded(child: Text(l.testnetLedger, style: AppText.caption.copyWith(color: AppColors.softText))),
                Text(formatTest(balance), style: AppText.mono(12.5, AppColors.amber)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.group});

  final GroupSummary group;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final active = group.isActiveMember;
    final canInvite = group.myRole == MemberRole.administrator || group.myRole == MemberRole.secretary || group.myRole == MemberRole.chairperson;
    // Only actions this member's role and status allow are shown.
    final actions = <(String, IconData, VoidCallback, bool)>[
      if (active) (l.contribute, SxIcons.add, () => context.push(Routes.contribute), true),
      if (active) (l.requestLoan, SxIcons.loans, () => context.go(Routes.loans), false),
      if (active) (l.sendMoney, SxIcons.send, () => showSxSnack(context, l.featureComingNext(l.sendMoney)), false),
      if (active) (l.requestPayout, SxIcons.moneyIn, () => showSxSnack(context, l.featureComingNext(l.requestPayout)), false),
      if (canInvite) (l.inviteMember, SxIcons.invite, () => context.go(Routes.vault), false),
      (l.viewReports, SxIcons.reports, () => showSxSnack(context, l.featureComingNext(l.viewReports)), false),
    ];
    return LayoutBuilder(builder: (context, c) {
      final w = (c.maxWidth / 3).floorToDouble();
      return Wrap(
        runSpacing: 18,
        children: [
          for (final a in actions)
            SizedBox(
              width: w,
              child: _QuickAction(label: a.$1, icon: a.$2, onTap: a.$3, highlight: a.$4),
            ),
        ],
      );
    });
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.label, required this.icon, required this.onTap, required this.highlight});

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: highlight ? AppColors.lime : AppColors.surface,
                border: Border.all(color: highlight ? AppColors.lime : AppColors.line),
              ),
              child: Icon(icon, size: 22, color: highlight ? AppColors.obsidian : AppColors.white),
            ),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, maxLines: 2, style: AppText.small.copyWith(color: AppColors.softText, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _PulseCard extends ConsumerStatefulWidget {
  const _PulseCard({required this.item, required this.groupId});

  final PulseItem item;
  final String groupId;

  @override
  ConsumerState<_PulseCard> createState() => _PulseCardState();
}

class _PulseCardState extends ConsumerState<_PulseCard> {
  late PulseItem _item = widget.item;
  bool _busy = false;

  @override
  void didUpdateWidget(_PulseCard old) {
    super.didUpdateWidget(old);
    if (old.item != widget.item) _item = widget.item;
  }

  Future<void> _react() async {
    if (_busy) return;
    final before = _item;
    setState(() {
      _busy = true;
      _item = _item.copyWith(reactedByMe: !_item.reactedByMe, reactions: _item.reactions + (_item.reactedByMe ? -1 : 1));
    });
    try {
      final updated = await ref.read(homeRepositoryProvider).toggleReaction(widget.groupId, _item.id);
      if (mounted) setState(() => _item = updated);
    } catch (e) {
      if (mounted) {
        setState(() => _item = before);
        showSxSnack(context, context.l10n.errorMessage(e), error: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _encourage() async {
    final l = context.l10n;
    try {
      await ref.read(homeRepositoryProvider).sendEncouragement(widget.groupId, _item.id);
      if (mounted) showSxSnack(context, l.encouragementSent);
    } catch (e) {
      if (mounted) showSxSnack(context, l.errorMessage(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (icon, color) = switch (_item.kind) {
      PulseKind.milestone => (SxIcons.star, AppColors.lime),
      PulseKind.deadline => (SxIcons.calendar, AppColors.violet),
      PulseKind.announcement => (SxIcons.announcement, AppColors.violet),
      PulseKind.newMember => (SxIcons.invite, AppColors.emerald),
      PulseKind.payout => (SxIcons.payout, AppColors.emerald),
    };
    return SxCard(
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: AppColors.tint(color, 0.14), borderRadius: BorderRadius.circular(AppRadius.smallTile)),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_item.title, style: AppText.cardTitle),
                  const SizedBox(height: 2),
                  Text(_item.subtitle, style: AppText.caption),
                ],
              ),
            ),
          ],
        ),
        if (_item.canReact)
          Row(
            children: [
              _ReactionButton(
                icon: _item.reactedByMe ? SxIcons.heartFilled : SxIcons.heart,
                iconColor: AppColors.rose,
                label: '${_item.reactions}',
                semanticLabel: _item.reactedByMe ? l.removeReaction : l.react,
                onTap: _react,
              ),
              const SizedBox(width: 8),
              _ReactionButton(icon: SxIcons.chat, label: l.sendEncouragement, onTap: _encourage),
            ],
          ),
      ],
    );
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({required this.icon, required this.label, required this.onTap, this.iconColor = AppColors.white, this.semanticLabel});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color iconColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: AppColors.surface2,
        shape: const StadiumBorder(side: BorderSide(color: AppColors.line)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: AppSizes.minTouch,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Text(label, style: AppText.bodySmall.copyWith(color: AppColors.white, fontSize: 13)),
            ]),
          ),
        ),
      ),
    );
  }
}

