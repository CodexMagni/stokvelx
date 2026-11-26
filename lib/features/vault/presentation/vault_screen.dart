import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/formatting/dates.dart';
import '../../../core/state/group_context.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_card.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_pill.dart';
import '../../../core/widgets/sx_progress_bar.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../core/widgets/sx_section_header.dart';
import '../../../core/widgets/sx_segmented_tabs.dart';
import '../../../core/widgets/sx_stat_tile.dart';
import '../../../core/widgets/sx_transaction_tile.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../../shared/domain/models.dart';
import '../../groups/domain/group_repository.dart';
import '../domain/vault_repository.dart';

final vaultSummaryProvider = FutureProvider.autoDispose<VaultSummary?>((ref) async {
  final g = await ref.watch(currentGroupProvider.future);
  if (g == null) return null;
  return ref.watch(vaultRepositoryProvider).summary(g.id);
});

final joinCodeProvider = FutureProvider.autoDispose<JoinCode?>((ref) async {
  final g = await ref.watch(currentGroupProvider.future);
  if (g == null) return null;
  return ref.watch(groupRepositoryProvider).currentJoinCode(g.id);
});

enum VaultTab { verified, pending, testnet }

final vaultTabProvider = StateProvider.autoDispose<VaultTab>((ref) => VaultTab.verified);

final vaultRecordsProvider = FutureProvider.autoDispose.family<List<TransactionRecord>, Ledger>((ref, ledger) async {
  final g = await ref.watch(currentGroupProvider.future);
  if (g == null) return const [];
  return ref.watch(vaultRepositoryProvider).records(g.id, ledger);
});

class VaultScreen extends ConsumerWidget {
  const VaultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final group = ref.watch(currentGroupProvider).valueOrNull;
    final summary = ref.watch(vaultSummaryProvider);

    Future<void> refresh() async {
      ref
        ..invalidate(vaultSummaryProvider)
        ..invalidate(joinCodeProvider)
        ..invalidate(vaultRecordsProvider);
      await ref.read(vaultSummaryProvider.future);
    }

    return SxScreen(
      withNav: true,
      onRefresh: refresh,
      children: [
        Row(
          children: [
            Expanded(child: Semantics(header: true, child: Text(l.navVault, style: AppText.screenTitle))),
            if (group != null) _StatementButton(groupId: group.id),
          ],
        ),
        SxAsync<VaultSummary?>(
          value: summary,
          onRetry: () => ref.invalidate(vaultSummaryProvider),
          loading: const SxPageSkeleton(heroHeight: 120, rows: 3),
          data: (s) => s == null ? SxEmptyView(message: l.noGroupYet, icon: SxIcons.community) : _Summary(summary: s),
        ),
        if (group != null) _JoinCodeCard(group: group),
        if (group != null) _Records(pendingCount: summary.valueOrNull?.pendingCount ?? 0),
      ],
    );
  }
}

class _StatementButton extends ConsumerStatefulWidget {
  const _StatementButton({required this.groupId});

  final String groupId;

  @override
  ConsumerState<_StatementButton> createState() => _StatementButtonState();
}

class _StatementButtonState extends ConsumerState<_StatementButton> {
  bool _busy = false;

  Future<void> _request() async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      await ref.read(vaultRepositoryProvider).requestStatement(widget.groupId);
      if (mounted) showSxSnack(context, l.statementRequested);
    } catch (e) {
      if (mounted) showSxSnack(context, l.errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SxButton(
        label: context.l10n.statement,
        icon: SxIcons.download,
        variant: SxButtonVariant.dark,
        compact: true,
        expand: false,
        isLoading: _busy,
        onPressed: _request,
      );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.summary});

  final VaultSummary summary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.verifiedBalanceZar, style: AppText.caption.copyWith(fontSize: 13)),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: MoneyText(
            s.verifiedBalanceCents,
            style: AppText.displayAmount(38),
            mutedCents: true,
            centsStyle: AppText.displayAmount(38).copyWith(color: AppColors.muted),
          ),
        ),
        const SizedBox(height: 4),
        Row(children: [
          const Icon(SxIcons.moneyIn, size: 15, color: AppColors.emerald),
          const SizedBox(width: 4),
          MoneyText(s.collectedThisMonthCents, style: AppText.caption.copyWith(color: AppColors.emerald, fontSize: 13)),
          const SizedBox(width: 4),
          Text(l.collectedThisMonth, style: AppText.caption.copyWith(color: AppColors.emerald, fontSize: 13)),
        ]),
        const SizedBox(height: AppSpacing.section),
        SxGrid2(
          children: [
            SxStatTile(label: l.availableFunds, cents: s.availableCents),
            SxStatTile(label: l.reservedForPayouts, cents: s.reservedCents),
            SxStatTile(label: l.outstandingLoans, cents: s.outstandingLoansCents, color: AppColors.amber),
            SxStatTile(label: l.totalRepayments, cents: s.totalRepaymentsCents, color: AppColors.emerald),
            SxStatTile(label: l.totalContributions, cents: s.totalContributionsCents),
            SxStatTile(label: l.collectionRate, value: '${(s.collectionRate * 100).round()}%', color: AppColors.lime),
          ],
        ),
      ],
    );
  }
}

/// The rotating 5-digit code with a live countdown. When it reaches zero the
/// card fetches the new code from the backend.
class _JoinCodeCard extends ConsumerStatefulWidget {
  const _JoinCodeCard({required this.group});

  final GroupSummary group;

  @override
  ConsumerState<_JoinCodeCard> createState() => _JoinCodeCardState();
}

class _JoinCodeCardState extends ConsumerState<_JoinCodeCard> {
  Timer? _ticker;
  bool _rotating = false;
  bool _refetching = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final code = ref.read(joinCodeProvider).valueOrNull;
    if (code != null && !DateTime.now().isBefore(code.expiresAt) && !_refetching) {
      _refetching = true;
      ref.invalidate(joinCodeProvider);
      ref.read(joinCodeProvider.future).whenComplete(() => _refetching = false);
    }
    setState(() {});
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _rotate() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l.rotateCodeTitle, style: AppText.sectionTitle),
        content: Text(l.rotateCodeBody, style: AppText.bodySmall),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.rotateNow)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _rotating = true);
    try {
      await ref.read(groupRepositoryProvider).rotateJoinCode(widget.group.id);
      ref.invalidate(joinCodeProvider);
      if (mounted) showSxSnack(context, l.codeRotated);
    } catch (e) {
      if (mounted) showSxSnack(context, l.errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _rotating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final codeAsync = ref.watch(joinCodeProvider);
    return SxCard(
      gap: 14,
      children: [
        Row(children: [
          Expanded(child: Text(l.groupJoinCode, style: AppText.label)),
          SxPill(label: l.rotatesEvery5h, tone: SxTone.info),
        ]),
        codeAsync.when(
          skipLoadingOnRefresh: false,
          loading: () => const SxSkeleton(height: 54),
          error: (e, _) => SxErrorView(error: e, compact: true, onRetry: () => ref.invalidate(joinCodeProvider)),
          data: (code) {
            if (code == null) return const SizedBox.shrink();
            final left = code.expiresAt.difference(DateTime.now());
            final frac = code.window.inSeconds == 0 ? 0.0 : left.inSeconds / code.window.inSeconds;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        label: l.joinCodeSemantics(code.code.split('').join(' ')),
                        excludeSemantics: true,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(code.code, style: AppText.mono(40, AppColors.lime).copyWith(letterSpacing: 4.8)),
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(l.expiresIn, style: AppText.small.copyWith(fontSize: 11)),
                        const SizedBox(height: 2),
                        Text(SxDates.hms(left), style: AppText.mono(18, AppColors.white)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SxProgressBar(value: frac, height: 6, semanticsLabel: l.timeLeftOnCode),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SxButton(
                        label: l.copyInvite,
                        icon: SxIcons.copy,
                        variant: SxButtonVariant.dark,
                        compact: true,
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: l.inviteMessage(widget.group.name, code.code)));
                          if (context.mounted) showSxSnack(context, l.inviteCopied);
                        },
                      ),
                    ),
                    // Hidden for non-admins; the backend enforces it too.
                    if (widget.group.isAdmin) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: SxButton(
                          label: l.rotateNow,
                          icon: SxIcons.instant,
                          variant: SxButtonVariant.dark,
                          compact: true,
                          isLoading: _rotating,
                          onPressed: _rotate,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            );
          },
        ),
        Text(l.rotationNote, style: AppText.small.copyWith(fontSize: 11.5)),
      ],
    );
  }
}

class _Records extends ConsumerWidget {
  const _Records({required this.pendingCount});

  final int pendingCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tab = ref.watch(vaultTabProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SxSectionHeader(title: l.records),
        const SizedBox(height: 12),
        SxSegmentedTabs<VaultTab>(
          options: VaultTab.values,
          selected: tab,
          semanticLabel: l.ledger,
          labelOf: (t) => switch (t) {
            VaultTab.verified => l.tabVerifiedZar,
            VaultTab.pending => l.tabPending(pendingCount),
            VaultTab.testnet => l.tabTestnet,
          },
          onChanged: (t) => ref.read(vaultTabProvider.notifier).state = t,
        ),
        const SizedBox(height: 4),
        switch (tab) {
          VaultTab.verified => _LedgerList(ledger: Ledger.verifiedZar, empty: l.noVerifiedRecords),
          VaultTab.pending => _LedgerList(ledger: Ledger.pendingZar, empty: l.noPendingRecords),
          VaultTab.testnet => const _TestnetTab(),
        },
      ],
    );
  }
}

class _LedgerList extends ConsumerWidget {
  const _LedgerList({required this.ledger, required this.empty});

  final Ledger ledger;
  final String empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final records = ref.watch(vaultRecordsProvider(ledger));
    return SxAsync<List<TransactionRecord>>(
      value: records,
      loading: const SxPageSkeleton(heroHeight: 0, rows: 3),
      onRetry: () => ref.invalidate(vaultRecordsProvider(ledger)),
      data: (list) => list.isEmpty
          ? SxEmptyView(message: empty)
          : Column(
              children: [
                for (final r in list)
                  SxTransactionTile(
                    record: r,
                    showStatus: false,
                    trailingNote: ledger == Ledger.verifiedZar ? l.matched : l.txStatus(r.status),
                  ),
              ],
            ),
    );
  }
}

class _TestnetTab extends StatelessWidget {
  const _TestnetTab();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SxLinkCard(
        icon: SxIcons.link,
        iconColor: AppColors.amber,
        title: l.testnetLedger,
        subtitle: l.testnetTabNote,
        onTap: () => showSxSnack(context, l.testnetOpenFromHome),
      ),
    );
  }
}
