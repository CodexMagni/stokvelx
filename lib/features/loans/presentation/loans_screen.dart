import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/network/idempotency.dart';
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
import '../../../core/widgets/sx_pill.dart';
import '../../../core/widgets/sx_progress_bar.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../core/widgets/sx_section_header.dart';
import '../../../core/widgets/sx_stat_tile.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../domain/loan_calculator.dart';
import '../domain/loan_repository.dart';

final loansOverviewProvider = FutureProvider.autoDispose<LoansOverview?>((ref) async {
  final g = await ref.watch(currentGroupProvider.future);
  if (g == null) return null;
  return ref.watch(loanRepositoryProvider).overview(g.id);
});

class LoansScreen extends ConsumerWidget {
  const LoansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final overview = ref.watch(loansOverviewProvider);
    final policy = overview.valueOrNull?.policy;
    return SxScreen(
      withNav: true,
      onRefresh: () async {
        ref.invalidate(loansOverviewProvider);
        await ref.read(loansOverviewProvider.future);
      },
      children: [
        Row(
          children: [
            Expanded(child: Semantics(header: true, child: Text(l.navLoans, style: AppText.screenTitle))),
            if (policy != null)
              SxPill(
                label: l.groupRule(_formatRate(policy.ratePercent), policy.method == ChargeMethod.flat ? l.flat : l.reducingBalance),
                tone: SxTone.lime,
              ),
          ],
        ),
        SxAsync<LoansOverview?>(
          value: overview,
          onRetry: () => ref.invalidate(loansOverviewProvider),
          data: (o) => o == null
              ? SxEmptyView(message: l.noGroupYet)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (o.activeLoan != null) ...[_ActiveLoanCard(loan: o.activeLoan!), const SizedBox(height: AppSpacing.section)],
                    _Calculator(policy: o.policy),
                  ],
                ),
        ),
      ],
    );
  }
}

String _formatRate(double r) => r == r.roundToDouble() ? r.toStringAsFixed(0) : r.toStringAsFixed(1);

class _ActiveLoanCard extends StatelessWidget {
  const _ActiveLoanCard({required this.loan});

  final ActiveLoan loan;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SxCard(
      gap: 14,
      children: [
        Row(children: [
          Expanded(child: Text(l.activeLoan, style: AppText.caption.copyWith(fontSize: 13))),
          SxPill(label: l.repayingProgress(loan.instalmentsPaid, loan.instalments), tone: SxTone.success),
        ]),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.remaining, style: AppText.small),
                MoneyText(loan.remainingCents, style: AppText.displayAmount(26)),
              ]),
            ),
            if (loan.nextDueDate != null)
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(l.nextInstalment, style: AppText.small),
                Text(SxDates.dayMonthYear(loan.nextDueDate!), style: AppText.bodyStrong.copyWith(fontSize: 14, fontWeight: FontWeight.w700)),
              ]),
          ],
        ),
        SxProgressBar(value: loan.progress, color: AppColors.emerald, semanticsLabel: l.loanRepaid),
        Row(children: [
          Expanded(
            child: SxButton(label: l.repayNow, variant: SxButtonVariant.lime, compact: true, onPressed: () => context.push(Routes.contribute)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SxButton(
              label: l.settleEarly,
              variant: SxButtonVariant.dark,
              compact: true,
              onPressed: () => showSxSnack(context, l.featureComingNext(l.settleEarly)),
            ),
          ),
        ]),
      ],
    );
  }
}

/// Live loan calculator. Maths lives in [LoanCalculator]; the backend
/// recalculates on submission and is the source of truth.
class _Calculator extends ConsumerStatefulWidget {
  const _Calculator({required this.policy});

  final LoanPolicy policy;

  @override
  ConsumerState<_Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends ConsumerState<_Calculator> {
  late int _amount = (500000).clamp(widget.policy.minCents, widget.policy.maxCents);
  int _months = 3;
  late double _rate = widget.policy.ratePercent;
  bool _submitting = false;
  String _key = newIdempotencyKey();

  static const _calc = LoanCalculator();

  DateTime get _firstDue {
    final now = DateTime.now();
    return DateTime(now.year, now.month + 2, 0); // end of next month
  }

  Future<void> _apply() async {
    final l = context.l10n;
    final group = ref.read(currentGroupProvider).valueOrNull;
    if (group == null || _submitting) return;
    setState(() => _submitting = true);
    try {
      await ref.read(loanRepositoryProvider).apply(
            LoanApplication(groupId: group.id, principalCents: _amount, months: _months, idempotencyKey: _key),
          );
      _key = newIdempotencyKey();
      if (mounted) showSxSnack(context, l.loanSubmitted);
    } catch (e) {
      if (mounted) showSxSnack(context, l.errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = widget.policy;
    final quote = _calc.quote(principalCents: _amount, months: _months, ratePercent: _rate, method: p.method, firstDueDate: _firstDue);
    final divisions = ((p.maxCents - p.minCents) / p.stepCents).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SxSectionHeader(title: l.loanCalculator),
        const SizedBox(height: 14),
        SxCard(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text(l.amount, style: AppText.label)),
                Text(formatZar(_amount), style: AppText.displayAmount(28)),
              ],
            ),
            Slider(
              value: _amount.toDouble(),
              min: p.minCents.toDouble(),
              max: p.maxCents.toDouble(),
              divisions: divisions > 0 ? divisions : null,
              label: formatZar(_amount),
              semanticFormatterCallback: (v) => formatZar(v.round()),
              onChanged: (v) => setState(() => _amount = (v / p.stepCents).round() * p.stepCents),
            ),
            Row(children: [
              Text(formatZarWhole(p.minCents), style: AppText.small.copyWith(fontSize: 11.5)),
              const Spacer(),
              Text(l.groupLimit(formatZarWhole(p.maxCents)), style: AppText.small.copyWith(fontSize: 11.5)),
            ]),
            Text(l.repayOver, style: AppText.label),
            SxChipGroup<int>(
              options: LoanCalculator.allowedMonths,
              selected: _months,
              semanticLabel: l.repaymentPeriod,
              labelOf: (m) => l.monthsShort(m),
              onChanged: (m) => setState(() => _months = m),
            ),
            Row(
              children: [
                Expanded(child: Text(l.serviceCharge, style: AppText.label)),
                _StepButton(icon: Icons.remove_rounded, label: l.lowerCharge, onTap: _rate <= 0 ? null : () => setState(() => _rate = (_rate - 0.5).clamp(0.0, 20.0))),
                SizedBox(width: 56, child: Text('${_formatRate(_rate)}%', textAlign: TextAlign.center, style: AppText.statValue)),
                _StepButton(icon: Icons.add_rounded, label: l.raiseCharge, onTap: _rate >= 20 ? null : () => setState(() => _rate = (_rate + 0.5).clamp(0.0, 20.0))),
              ],
            ),
            Text(p.method == ChargeMethod.flat ? l.flatExplainer : l.reducingExplainer, style: AppText.small.copyWith(height: 1.45)),
          ],
        ),
        const SizedBox(height: 14),
        SxGrid2(
          children: [
            SxStatTile(label: l.principal, cents: quote.principalCents),
            SxStatTile(label: l.serviceCharge, cents: quote.chargeCents, color: AppColors.amber),
            SxStatTile(label: l.totalRepayable, cents: quote.totalCents),
            SxStatTile(label: l.eachInstalment, cents: quote.instalmentCents, gradient: AppColors.violetGradient),
          ],
        ),
        const SizedBox(height: 14),
        SxCard(
          gap: 6,
          children: [
            Text(l.repaymentSchedule, style: AppText.label.copyWith(fontWeight: FontWeight.w700)),
            Row(children: [
              const SizedBox(width: 36),
              const Spacer(),
              SizedBox(width: 86, child: Text(l.instalment, textAlign: TextAlign.right, style: AppText.small.copyWith(fontSize: 11))),
              SizedBox(width: 92, child: Text(l.balanceAfter, textAlign: TextAlign.right, style: AppText.small.copyWith(fontSize: 11))),
            ]),
            for (final r in quote.schedule)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(8)),
                      child: Text('${r.number}', style: AppText.small.copyWith(fontSize: 11.5)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(SxDates.dayMonthYear(r.dueDate), style: AppText.bodySmall.copyWith(fontSize: 13))),
                    SizedBox(width: 86, child: MoneyText(r.instalmentCents, textAlign: TextAlign.right, style: AppText.amount.copyWith(fontSize: 13, fontWeight: FontWeight.w600))),
                    SizedBox(width: 92, child: MoneyText(r.balanceAfterCents, textAlign: TextAlign.right, style: AppText.amount.copyWith(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.muted))),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        SxLinkCard(
          icon: Icons.people_outline_rounded,
          title: l.addGuarantor,
          subtitle: l.guarantorCapacity(p.guarantorsWithCapacity),
          iconColor: AppColors.violet,
          trailing: const SxAvatarStack(names: ['Naledi Khumalo', 'Sipho Dlamini'], size: 30),
          onTap: () => showSxSnack(context, l.featureComingNext(l.addGuarantor)),
        ),
        const SizedBox(height: 14),
        SxButton(label: l.applyFor(formatZar(_amount)), isLoading: _submitting, onPressed: _apply),
        const SizedBox(height: 8),
        Text(l.underReviewNote, textAlign: TextAlign.center, style: AppText.small.copyWith(height: 1.45)),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: AppColors.surface2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(width: 44, height: 44, child: Icon(icon, color: onTap == null ? AppColors.muted : AppColors.white, size: 20)),
          ),
        ),
      );
}
