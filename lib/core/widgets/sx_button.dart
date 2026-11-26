import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum SxButtonVariant { primary, lime, ghost, dark, danger }

/// The one button used across StokvelX. While [isLoading] it ignores taps,
/// which (with idempotency keys) keeps money actions double-tap safe.
class SxButton extends StatelessWidget {
  const SxButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SxButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.compact = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final SxButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool compact;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (variant) {
      SxButtonVariant.primary => (AppColors.violet, AppColors.white, null),
      SxButtonVariant.lime => (AppColors.lime, AppColors.obsidian, null),
      SxButtonVariant.ghost => (Colors.transparent, AppColors.white, AppColors.ghostBorder),
      SxButtonVariant.dark => (AppColors.surface2, AppColors.white, AppColors.line),
      SxButtonVariant.danger => (Colors.transparent, AppColors.rose, AppColors.rose.withValues(alpha: 0.35)),
    };
    final disabled = onPressed == null || isLoading;
    final height = compact ? AppSizes.compactButton : AppSizes.button;
    final textStyle = (compact ? AppText.buttonCompact : AppText.button).copyWith(color: fg);

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: compact ? 17 : 19, color: fg), const SizedBox(width: 8)],
              // Flexible only when the width is bounded (expanded buttons);
              // a shrink-wrapped button may sit in an unbounded Row.
              if (expand)
                Flexible(child: Text(label, style: textStyle, overflow: TextOverflow.ellipsis, maxLines: 1))
              else
                Text(label, style: textStyle, maxLines: 1),
            ],
          );

    return Semantics(
      button: true,
      enabled: !disabled,
      child: Opacity(
        opacity: onPressed == null && !isLoading ? 0.45 : 1,
        child: SizedBox(
          width: expand ? double.infinity : null,
          height: height,
          child: Material(
            color: bg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.button),
              side: border == null ? BorderSide.none : BorderSide(color: border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: disabled
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      onPressed!();
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Text-style link button, e.g. "Forgot password?" or "See all".
class SxLinkButton extends StatelessWidget {
  const SxLinkButton({super.key, required this.label, required this.onPressed, this.color = AppColors.violet, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 18, color: color), const SizedBox(width: 6)],
          Text(label, style: AppText.label.copyWith(color: color, fontSize: 13.5)),
        ],
      ),
    );
  }
}
