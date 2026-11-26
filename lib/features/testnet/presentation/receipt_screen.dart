import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/di/providers.dart';
import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_card.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_notice_banner.dart';
import '../../../core/widgets/sx_pill.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../core/widgets/sx_top_bar.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/domain/models.dart';

final testnetTxProvider = FutureProvider.autoDispose.family<TestnetTransaction, String>(
  (ref, hash) => ref.watch(testnetRepositoryProvider).byHash(hash),
);

/// Receipt for an Avalanche Fuji testnet transaction. TEST tokens are not
/// rand; this screen says so before anything else.
class ReceiptScreen extends ConsumerWidget {
  const ReceiptScreen({super.key, required this.txHash});

  final String txHash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tx = ref.watch(testnetTxProvider(txHash));
    return SxScreen(
      children: [
        SxTopBar(title: l.testnetReceipt, backLabel: l.back),
        SxNoticeBanner(message: l.testnetWarning, boldPhrase: l.testNetworkPhrase, tone: SxTone.warning),
        SxAsync<TestnetTransaction>(
          value: tx,
          onRetry: () => ref.invalidate(testnetTxProvider(txHash)),
          data: (t) => _ReceiptBody(tx: t),
        ),
      ],
    );
  }
}

class _ReceiptBody extends StatelessWidget {
  const _ReceiptBody({required this.tx});

  final TestnetTransaction tx;

  Future<void> _copy(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) showSxSnack(context, context.l10n.copied);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final amount = formatTest(tx.amountTest);
    final tokenIndex = amount.lastIndexOf(' TEST');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.tint(tx.confirmed ? AppColors.emerald : AppColors.amber, 0.14),
            ),
            child: Icon(tx.confirmed ? SxIcons.check : SxIcons.clock, size: 30, color: tx.confirmed ? AppColors.emerald : AppColors.amber),
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: amount.substring(0, tokenIndex)),
              const TextSpan(text: ' TEST', style: TextStyle(color: AppColors.amber)),
            ]),
            style: AppText.displayAmount(36),
          ),
          const SizedBox(height: 6),
          Text(tx.description, style: AppText.caption.copyWith(fontSize: 13)),
          const SizedBox(height: 8),
          SxPill(
            label: tx.confirmed ? l.confirmedBlocks(tx.confirmations) : l.awaitingConfirmation,
            tone: tx.confirmed ? SxTone.success : SxTone.warning,
          ),
        ]),
        const SizedBox(height: AppSpacing.section),
        SxCard(
          gap: 0,
          children: [
            _Row(label: l.network, value: l.networkValue(tx.networkName, tx.chainId)),
            _Row(label: l.transactionHash, value: shortenHash(tx.hash), full: tx.hash, mono: true, color: const Color(0xFFC9B9FF), onCopy: _copy),
            _Row(label: l.fromLabel, value: shortenHash(tx.from), full: tx.from, mono: true, onCopy: _copy),
            _Row(label: l.toGroupVault, value: shortenHash(tx.to), full: tx.to, mono: true, onCopy: _copy),
            _Row(label: l.block, value: tx.block.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ','), mono: true),
            _Row(label: l.time, value: '${SxDates.receiptTime(tx.at)} SAST'),
            _Row(label: l.stokvelxReference, value: tx.reference, mono: true, color: AppColors.lime, last: true),
          ],
        ),
        const SizedBox(height: AppSpacing.section),
        Row(children: [
          Expanded(child: SxButton(label: l.copyHash, icon: SxIcons.copy, variant: SxButtonVariant.dark, onPressed: () => _copy(context, tx.hash))),
          const SizedBox(width: 10),
          Expanded(
            child: SxButton(
              label: l.explorer,
              icon: SxIcons.external,
              variant: SxButtonVariant.dark,
              onPressed: () async {
                final ok = await launchUrl(Uri.parse(tx.explorerUrl), mode: LaunchMode.externalApplication);
                if (!ok && context.mounted) {
                  await _copy(context, tx.explorerUrl);
                  if (context.mounted) showSxSnack(context, l.explorerLinkCopied);
                }
              },
            ),
          ),
        ]),
        const SizedBox(height: 12),
        SxButton(label: l.downloadReceipt, icon: SxIcons.download, onPressed: () => showSxSnack(context, l.featureComingNext(l.downloadReceipt))),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.full, this.mono = false, this.color, this.last = false, this.onCopy});

  final String label;
  final String value;

  /// Full value copied on long-press (hashes and addresses).
  final String? full;
  final bool mono;
  final Color? color;
  final bool last;
  final Future<void> Function(BuildContext, String)? onCopy;

  @override
  Widget build(BuildContext context) {
    final style = mono ? AppText.mono(12.5, color ?? const Color(0xFFE6E6EE)) : AppText.bodySmall.copyWith(color: color ?? const Color(0xFFE6E6EE), fontSize: 13.5);
    return Semantics(
      label: '$label: ${full ?? value}',
      excludeSemantics: true,
      child: InkWell(
        onLongPress: full == null || onCopy == null ? null : () => onCopy!(context, full!),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: AppColors.line))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.caption.copyWith(fontSize: 13.5)),
              const SizedBox(width: 16),
              Expanded(child: Text(value, textAlign: TextAlign.right, style: style)),
            ],
          ),
        ),
      ),
    );
  }
}
