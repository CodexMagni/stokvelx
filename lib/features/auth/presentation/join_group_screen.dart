import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/formatting/money.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/sx_button.dart';
import '../../../core/widgets/sx_card.dart';
import '../../../core/widgets/sx_icons.dart';
import '../../../core/widgets/sx_pill.dart';
import '../../../core/widgets/sx_progress_bar.dart';
import '../../../core/widgets/sx_screen.dart';
import '../../../core/widgets/sx_top_bar.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/labels.dart';
import '../../groups/domain/group_repository.dart';

/// Step 1 of joining: enter and verify the group's rotating 5-digit code.
class JoinGroupScreen extends ConsumerStatefulWidget {
  const JoinGroupScreen({super.key});

  @override
  ConsumerState<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends ConsumerState<JoinGroupScreen> {
  final _code = TextEditingController();
  final _focus = FocusNode();
  bool _verifying = false;
  JoinCodePreview? _preview;
  String? _error;

  @override
  void initState() {
    super.initState();
    _code.addListener(_onChanged);
  }

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged() {
    setState(() {
      if (_code.text.length < 5) {
        _preview = null;
        _error = null;
      }
    });
    if (_code.text.length == 5 && !_verifying && _preview == null) _verify();
  }

  Future<void> _verify() async {
    final l = context.l10n;
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      final p = await ref.read(groupRepositoryProvider).verifyJoinCode(_code.text);
      if (mounted) setState(() => _preview = p);
      HapticFeedback.lightImpact();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.kind == ApiErrorKind.validation || e.kind == ApiErrorKind.notFound ? l.joinCodeInvalid : l.errorMessage(e));
    } catch (e) {
      if (mounted) setState(() => _error = l.errorMessage(e));
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = _preview;
    return SxScreen(
      children: [
        SxTopBar(title: l.joinGroupTitle, backLabel: l.back),
        const Row(
          children: [
            Expanded(child: SxProgressBar(value: 1, height: 4, color: AppColors.violet)),
            SizedBox(width: 6),
            Expanded(child: SxProgressBar(value: 0, height: 4)),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.joinStep(1, 2), style: AppText.overline.copyWith(color: AppColors.lime)),
            const SizedBox(height: 6),
            Semantics(header: true, child: Text(l.joinEnterCode, style: AppText.headline(24))),
            const SizedBox(height: 6),
            Text(l.joinCodeExplainer, style: AppText.body.copyWith(fontSize: 14.5)),
          ],
        ),
        _CodeBoxes(controller: _code, focusNode: _focus, verifying: _verifying, semanticLabel: l.joinCodeFieldLabel),
        if (_verifying)
          Row(children: [
            const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 10),
            Text(l.joinVerifying, style: AppText.caption),
          ])
        else if (_error != null)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(SxIcons.warning, size: 18, color: AppColors.rose),
            const SizedBox(width: 8),
            Expanded(child: Text(_error!, style: AppText.caption.copyWith(color: AppColors.rose))),
          ])
        else if (p != null)
          Row(children: [
            const Icon(SxIcons.check, size: 18, color: AppColors.emerald),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l.joinCodeVerified(l.shortDuration(p.validUntil.difference(DateTime.now()))),
                  style: AppText.caption.copyWith(color: AppColors.emerald)),
            ),
          ]),
        if (p != null) _GroupPreviewCard(preview: p),
        SxCard(
          gap: 14,
          children: [
            Text(l.joinNextYouWill, style: AppText.label.copyWith(fontWeight: FontWeight.w700)),
            _NextStep(icon: SxIcons.person, text: l.joinNextProfile),
            _NextStep(icon: SxIcons.upload, text: l.joinNextId),
            _NextStep(icon: SxIcons.file, text: l.joinNextAgreement),
            _NextStep(icon: SxIcons.clock, text: l.joinNextApproval),
          ],
        ),
        SxButton(
          label: l.continueLabel,
          onPressed: p == null ? null : () => _showStepTwo(context),
        ),
      ],
    );
  }

  void _showStepTwo(BuildContext context) {
    final l = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.joinStep(2, 2), style: AppText.overline.copyWith(color: AppColors.lime)),
              const SizedBox(height: 8),
              Text(l.joinStepTwoTitle, style: AppText.sectionTitle),
              const SizedBox(height: 8),
              Text(l.joinStepTwoBody, style: AppText.bodySmall),
              const SizedBox(height: 20),
              SxButton(label: l.close, variant: SxButtonVariant.dark, onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Five boxes backed by one hidden text field: auto-advance, paste and
/// backspace all work natively.
class _CodeBoxes extends StatelessWidget {
  const _CodeBoxes({required this.controller, required this.focusNode, required this.verifying, required this.semanticLabel});

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool verifying;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final text = controller.text;
    return Semantics(
      label: semanticLabel,
      textField: true,
      child: GestureDetector(
        onTap: focusNode.requestFocus,
        child: Stack(
          children: [
            Opacity(
              opacity: 0,
              child: SizedBox(
                height: 64,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  autofocus: true,
                  enabled: !verifying,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
                  autofillHints: const [AutofillHints.oneTimeCode],
                  showCursor: false,
                ),
              ),
            ),
            ListenableBuilder(
              listenable: focusNode,
              builder: (context, _) => Row(
                children: [
                  for (var i = 0; i < 5; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        height: 64,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.button),
                          border: Border.all(
                            width: 1.5,
                            color: focusNode.hasFocus && i == text.length.clamp(0, 4) ? AppColors.violet : AppColors.line,
                          ),
                        ),
                        child: Text(i < text.length ? text[i] : '', style: AppText.mono(28, AppColors.white)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupPreviewCard extends StatelessWidget {
  const _GroupPreviewCard({required this.preview});

  final JoinCodePreview preview;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final g = preview.group;
    Widget tile(String label, String value) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.surface2, borderRadius: BorderRadius.circular(AppRadius.smallTile)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.small.copyWith(fontSize: 11)),
                const SizedBox(height: 3),
                Text(value, style: AppText.bodyStrong.copyWith(fontSize: 14, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        );
    return SxCard(
      children: [
        Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(gradient: AppColors.violetGradient, borderRadius: BorderRadius.circular(16)),
              child: const Icon(SxIcons.community, color: AppColors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(g.name, style: AppText.cardTitle.copyWith(fontSize: 16)),
                  const SizedBox(height: 3),
                  Text('${l.category(g.category)} · ${g.area}', style: AppText.caption),
                ],
              ),
            ),
            SxPill(label: preview.isOpen ? l.groupOpen : l.groupFull, tone: preview.isOpen ? SxTone.success : SxTone.warning),
          ],
        ),
        Row(
          children: [
            tile(l.contribution, formatZar(g.contributionCents)),
            const SizedBox(width: 8),
            tile(l.frequencyLabel, l.frequency(g.frequency)),
            const SizedBox(width: 8),
            tile(l.members, '${g.memberCount} / ${g.memberLimit}'),
          ],
        ),
      ],
    );
  }
}

class _NextStep extends StatelessWidget {
  const _NextStep({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 18, color: AppColors.violet),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppText.bodySmall)),
        ],
      );
}
