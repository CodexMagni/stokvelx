import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../formatting/money.dart';
import '../state/privacy.dart';
import '../theme/app_typography.dart';

/// Every rand amount on screen goes through this widget so the privacy
/// toggle can hide all of them at once.
class MoneyText extends ConsumerWidget {
  const MoneyText(
    this.cents, {
    super.key,
    this.style,
    this.signed = false,
    this.mutedCents = false,
    this.centsStyle,
    this.textAlign,
  });

  final int cents;
  final TextStyle? style;
  final bool signed;

  /// Renders ".00" in a softer colour (vault headline).
  final bool mutedCents;
  final TextStyle? centsStyle;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(hideAmountsProvider);
    final base = style ?? AppText.amount;
    if (hidden) {
      return Semantics(label: 'Amount hidden', child: ExcludeSemantics(child: Text(maskedZar, style: base, textAlign: textAlign)));
    }
    final text = formatZar(cents, signed: signed);
    if (!mutedCents) return Text(text, style: base, textAlign: textAlign, maxLines: 1, overflow: TextOverflow.visible);
    final dot = text.lastIndexOf('.');
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: text.substring(0, dot), style: base),
        TextSpan(text: text.substring(dot), style: centsStyle ?? base.copyWith(color: base.color?.withValues(alpha: 0.55))),
      ]),
      textAlign: textAlign,
      maxLines: 1,
    );
  }
}
