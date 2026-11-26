import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'money_text.dart';

class SxStatTile extends StatelessWidget {
  const SxStatTile({super.key, required this.label, this.cents, this.value, this.color = AppColors.white, this.gradient})
      : assert(cents != null || value != null);

  final String label;

  /// Rand amount (respects the privacy toggle) …
  final int? cents;

  /// … or a plain value such as "94%".
  final String? value;
  final Color color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final style = AppText.statValue.copyWith(color: color);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: gradient == null ? AppColors.surface : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(AppRadius.stat),
        border: gradient == null ? Border.all(color: AppColors.line) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.small.copyWith(color: gradient == null ? AppColors.muted : AppColors.white.withValues(alpha: 0.9))),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: cents != null ? MoneyText(cents!, style: style) : Text(value!, style: style),
          ),
        ],
      ),
    );
  }
}

/// Two equal columns whose rows grow with their content (safe at large text sizes).
class SxGrid2 extends StatelessWidget {
  const SxGrid2({super.key, required this.children, this.spacing = 10});

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      if (i > 0) rows.add(SizedBox(height: spacing));
      rows.add(IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: children[i]),
            SizedBox(width: spacing),
            Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox.shrink()),
          ],
        ),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}
