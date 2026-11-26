import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../l10n/labels.dart';
import '../../shared/domain/models.dart';
import '../formatting/dates.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'money_text.dart';
import 'sx_icons.dart';
import 'sx_pill.dart';

/// One row in a list of rand transactions.
class SxTransactionTile extends StatelessWidget {
  const SxTransactionTile({super.key, required this.record, this.showStatus = true, this.showReference = true, this.trailingNote, this.onTap});

  final TransactionRecord record;
  final bool showStatus;
  final bool showReference;

  /// Replaces the time, e.g. "Matched".
  final String? trailingNote;
  final VoidCallback? onTap;

  (IconData, Color) get _iconAndColor {
    if (record.status == TransactionStatus.pendingCheck || record.status == TransactionStatus.waitingToSend) {
      return (record.kind == TransactionKind.loanRepayment ? SxIcons.loanIcon : SxIcons.moneyIn, AppColors.amber);
    }
    return switch (record.kind) {
      TransactionKind.contribution => (SxIcons.moneyIn, AppColors.emerald),
      TransactionKind.loanRepayment => (SxIcons.loanIcon, AppColors.emerald),
      TransactionKind.payout || TransactionKind.withdrawal || TransactionKind.loanDisbursement => (SxIcons.payout, AppColors.rose),
      TransactionKind.transfer => (SxIcons.send, record.isIncoming ? AppColors.emerald : AppColors.rose),
      TransactionKind.adjustment => (SxIcons.adjust, AppColors.white),
    };
  }

  SxTone get _tone => switch (record.status) {
        TransactionStatus.confirmed => SxTone.success,
        TransactionStatus.pendingCheck || TransactionStatus.waitingToSend => SxTone.warning,
        TransactionStatus.paidOut => SxTone.neutral,
        TransactionStatus.rejected => SxTone.danger,
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (icon, color) = _iconAndColor;
    final amountColor = record.isIncoming ? AppColors.emerald : AppColors.rose;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color == AppColors.white ? AppColors.surface2 : AppColors.tint(color),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyStrong),
                  const SizedBox(height: 3),
                  Text(record.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption),
                  if (showReference) ...[
                    const SizedBox(height: 2),
                    Text(record.reference, style: AppText.mono(10.5)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                MoneyText(record.amountCents, signed: true, style: AppText.amount.copyWith(color: amountColor)),
                const SizedBox(height: 4),
                Text(trailingNote ?? SxDates.time(record.at), style: AppText.small),
                if (showStatus) ...[
                  const SizedBox(height: 4),
                  SxPill(label: l.txStatus(record.status), tone: _tone),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
