import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/providers.dart';
import '../../../core/formatting/dates.dart';
import '../../../core/formatting/money.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/idempotency.dart';
import '../../../core/router/app_router.dart';
import '../../../core/state/group_context.dart';
import '../../../core/state/offline_queue.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/async_states.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_card.dart';
import '../../../core/widgets/sx_chip_group.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_notice_banner.dart';
import '../../../core/widgets/sx_pill.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../core/widgets/sx_section_header.dart';
import '../../../core/widgets/sx_top_bar.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../home/presentation/home_providers.dart';
import '../../vault/presentation/vault_screen.dart';
import '../domain/contribution_repository.dart';

final paymentInstructionsProvider = FutureProvider.autoDispose<PaymentInstructions?>((ref) async {
  final g = await ref.watch(currentGroupProvider.future);
  if (g == null) return null;
  return ref.watch(contributionRepositoryProvider).instructions(g.id);
});

const _maxProofBytes = 2 * 1024 * 1024;

class ContributeScreen extends ConsumerStatefulWidget {
  const ContributeScreen({super.key});

  @override
  ConsumerState<ContributeScreen> createState() => _ContributeScreenState();
}

class _ContributeScreenState extends ConsumerState<ContributeScreen> {
  int? _amountCents;
  PaymentMethod _method = PaymentMethod.payShap;
  String? _proofPath;
  String? _proofName;
  bool _submitting = false;

  /// One key per intended payment: double taps and retries reuse it.
  String _idempotencyKey = newIdempotencyKey();

  static const _presets = [25000, 50000, 100000];

  Future<void> _pickOther(PaymentInstructions p) async {
    final l = context.l10n;
    final controller = TextEditingController();
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(l.otherAmount, style: AppText.sectionTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,6}(\.\d{0,2})?'))],
          decoration: const InputDecoration(prefixText: 'R '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          TextButton(
            onPressed: () {
              final v = double.tryParse(controller.text);
              Navigator.pop(ctx, v == null || v <= 0 ? null : (v * 100).round());
            },
            child: Text(l.done),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) setState(() => _amountCents = result);
  }

  Future<void> _pickProof() async {
    final l = context.l10n;
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: const ['png', 'jpg', 'jpeg', 'pdf']);
    final file = res?.files.single;
    if (file == null || file.path == null) return;
    if (file.size > _maxProofBytes) {
      if (mounted) showSxSnack(context, l.proofTooLarge, error: true);
      return;
    }
    // The server checks the real file content; this is only a quick pre-check.
    setState(() {
      _proofPath = file.path;
      _proofName = file.name;
    });
  }

  Future<void> _submit(String groupId, int amountCents) async {
    if (_submitting) return;
    final l = context.l10n;
    setState(() => _submitting = true);
    final submission = ContributionSubmission(
      groupId: groupId,
      amountCents: amountCents,
      method: _method,
      idempotencyKey: _idempotencyKey,
      proofFilePath: _proofPath,
    );
    // null = no result sheet (an error snack was shown instead).
    bool? queued;
    try {
      await ref.read(contributionRepositoryProvider).submit(submission);
      ref
        ..invalidate(homeDashboardProvider)
        ..invalidate(vaultSummaryProvider)
        ..invalidate(vaultRecordsProvider);
      _idempotencyKey = newIdempotencyKey();
      queued = false;
    } on ApiException catch (e) {
      if (e.isNetwork) {
        // Never drop a payment record because the signal dropped.
        await ref.read(offlineQueueProvider.notifier).enqueue(submission);
        queued = true;
      } else if (mounted) {
        showSxSnack(context, l.errorMessage(e), error: true);
      }
    } catch (e) {
      if (mounted) showSxSnack(context, l.errorMessage(e), error: true);
    } finally {
      // Stop the button spinner before the result sheet opens, so it never
      // keeps spinning behind the sheet. The sheet's modal barrier blocks
      // further taps while it is shown.
      if (mounted) setState(() => _submitting = false);
    }
    if (queued != null && mounted) await _showResult(success: !queued, queued: queued);
  }

  Future<void> _showResult({required bool success, bool queued = false}) async {
    final l = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.tint(queued ? AppColors.amber : AppColors.emerald, 0.14)),
                child: Icon(queued ? SxIcons.offline : SxIcons.check, size: 30, color: queued ? AppColors.amber : AppColors.emerald),
              ),
              const SizedBox(height: 14),
              Text(queued ? l.contributionQueuedTitle : l.contributionRecordedTitle, style: AppText.sectionTitle, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(queued ? l.contributionQueuedBody : l.contributionRecordedBody, style: AppText.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              SxButton(label: l.backToHome, onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
    if (mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final group = ref.watch(currentGroupProvider).valueOrNull;
    final instructions = ref.watch(paymentInstructionsProvider);
    return SxAsync<PaymentInstructions?>(
      value: instructions,
      onRetry: () => ref.invalidate(paymentInstructionsProvider),
      loading: const SxPageSkeleton(heroHeight: 140, rows: 3),
      wrap: (child) => SxScreen(children: [SxTopBar(title: l.contribute, backLabel: l.back), child]),
      data: (p) {
        if (p == null || group == null) {
          return SxScreen(children: [
            SxTopBar(title: l.contribute, backLabel: l.back),
            SxEmptyView(message: l.noGroupYet, icon: SxIcons.community),
          ]);
        }
        final amount = _amountCents ?? p.defaultAmountCents;
        final options = <int?>[..._presets, null];
        final selected = _presets.contains(amount) ? amount : null;
        return SxScreen(
          children: [
            SxTopBar(title: l.contribute, backLabel: l.back),
            Column(
              children: [
                Text('${p.groupName} · ${l.frequency(p.frequency)}', style: AppText.caption.copyWith(fontSize: 13), textAlign: TextAlign.center),
                const SizedBox(height: 6),
                MoneyText(
                  amount,
                  style: AppText.displayAmount(48),
                  mutedCents: true,
                  centsStyle: AppText.displayAmount(48).copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 6),
                SxPill(label: l.dueOn(SxDates.longDate(p.dueDate)), tone: SxTone.warning),
              ],
            ),
            SxChipGroup<int?>(
              options: options,
              selected: selected,
              semanticLabel: l.amount,
              labelOf: (v) => v == null ? (selected == null && _amountCents != null ? formatZar(amount).replaceAll('.00', '') : l.other) : formatZar(v).replaceAll('.00', ''),
              onChanged: (v) {
                if (v == null) {
                  _pickOther(p);
                } else {
                  setState(() => _amountCents = v);
                }
              },
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SxSectionHeader(title: l.payWith),
                const SizedBox(height: 10),
                _MethodCard(
                  title: l.payShap,
                  subtitle: l.payShapSubtitle,
                  icon: SxIcons.instant,
                  selected: _method == PaymentMethod.payShap,
                  onTap: () => setState(() => _method = PaymentMethod.payShap),
                ),
                const SizedBox(height: 10),
                _MethodCard(
                  title: l.eftTransfer,
                  subtitle: l.eftSubtitle,
                  icon: SxIcons.bank,
                  selected: _method == PaymentMethod.eft,
                  onTap: () => setState(() => _method = PaymentMethod.eft),
                ),
              ],
            ),
            SxCard(
              children: [
                Text(l.paymentInstructions, style: AppText.label.copyWith(fontWeight: FontWeight.w700)),
                _KeyValue(label: l.accountName, value: p.accountName),
                _KeyValue(label: l.bank, value: p.bankName),
                _KeyValue(label: l.accountNumber, value: p.accountNumber, mono: true),
                _ReferenceBox(reference: p.reference),
              ],
            ),
            _ProofTile(fileName: _proofName, onTap: _pickProof, onClear: () => setState(() => _proofPath = _proofName = null)),
            SxNoticeBanner(message: l.pendingNotice, boldPhrase: l.pendingWord),
            SxButton(label: l.iHavePaid, isLoading: _submitting, onPressed: () => _submit(group.id, amount)),
          ],
        );
      },
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({required this.title, required this.subtitle, required this.icon, required this.selected, required this.onTap});

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.stat),
          side: BorderSide(color: selected ? AppColors.violet : AppColors.line, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.stat),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, size: 20, color: selected ? AppColors.lime : AppColors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.bodyStrong),
                      const SizedBox(height: 2),
                      Text(subtitle, style: AppText.caption),
                    ],
                  ),
                ),
                Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: selected ? AppColors.violet : AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue({required this.label, required this.value, this.mono = false});

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.caption.copyWith(fontSize: 13.5)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: mono ? AppText.mono(13.5, AppColors.white) : AppText.bodyStrong.copyWith(fontSize: 13.5),
            ),
          ),
        ],
      );
}

class _ReferenceBox extends StatelessWidget {
  const _ReferenceBox({required this.reference});

  final String reference;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(AppRadius.smallTile),
        border: Border.all(color: AppColors.lime.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.yourReference, style: AppText.small.copyWith(fontSize: 11.5)),
                const SizedBox(height: 2),
                SelectableText(reference, style: AppText.mono(16, AppColors.lime)),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: l.copyReference,
            excludeSemantics: true,
            child: Material(
              color: AppColors.lime.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: reference));
                  if (context.mounted) showSxSnack(context, l.referenceCopied);
                },
                child: const SizedBox(width: 44, height: 44, child: Icon(SxIcons.copy, size: 18, color: AppColors.lime)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProofTile extends StatelessWidget {
  const _ProofTile({required this.fileName, required this.onTap, required this.onClear});

  final String? fileName;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final has = fileName != null;
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.stat),
        side: BorderSide(color: has ? AppColors.emerald.withValues(alpha: 0.5) : AppColors.ghostBorder, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.stat),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Icon(has ? SxIcons.file : SxIcons.upload, size: 22, color: has ? AppColors.emerald : AppColors.violet),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(has ? fileName! : l.uploadProof, style: AppText.bodyStrong.copyWith(fontSize: 14.5), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(has ? l.proofAttached : l.uploadProofHint, style: AppText.small),
                  ],
                ),
              ),
              if (has)
                IconButton(
                  tooltip: l.removeFile,
                  onPressed: onClear,
                  icon: const Icon(SxIcons.close, color: AppColors.muted, size: 20),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

