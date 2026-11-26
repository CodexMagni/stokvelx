import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class SxCard extends StatelessWidget {
  const SxCard({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.gap = AppSpacing.md,
    this.borderColor,
    this.color = AppColors.surface,
    this.gradient,
    this.radius = AppRadius.card,
    this.onTap,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final double gap;
  final Color? borderColor;
  final Color color;
  final Gradient? gradient;
  final double radius;
  final VoidCallback? onTap;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ],
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: gradient == null ? Border.all(color: borderColor ?? AppColors.line) : null,
      ),
      child: onTap == null
          ? content
          : Material(
              type: MaterialType.transparency,
              child: InkWell(borderRadius: BorderRadius.circular(radius), onTap: onTap, child: content),
            ),
    );
  }
}

/// A tappable row card: icon tile, title + subtitle, trailing chevron.
class SxLinkCard extends StatelessWidget {
  const SxLinkCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor = AppColors.lime,
    this.gradient,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color iconColor;
  final Gradient? gradient;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final onGradient = gradient != null;
    return Semantics(
      button: true,
      child: SxCard(
        gradient: gradient,
        onTap: onTap,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: onGradient ? AppColors.obsidian.withValues(alpha: 0.28) : AppColors.tint(iconColor, 0.14),
                  borderRadius: BorderRadius.circular(AppRadius.smallTile),
                ),
                child: Icon(icon, size: 22, color: onGradient ? AppColors.white : iconColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.cardTitle),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12.5, color: onGradient ? AppColors.white.withValues(alpha: 0.9) : AppColors.muted),
                    ),
                  ],
                ),
              ),
              trailing ?? Icon(Icons.chevron_right_rounded, color: onGradient ? AppColors.white : AppColors.muted),
            ],
          ),
        ],
      ),
    );
  }
}
