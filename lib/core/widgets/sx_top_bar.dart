import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'sx_icons.dart';

class SxTopBar extends StatelessWidget {
  const SxTopBar({super.key, this.title, this.onBack, this.trailing, required this.backLabel});

  final String? title;
  final VoidCallback? onBack;
  final Widget? trailing;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SxSquareIconButton(
          icon: SxIcons.back,
          semanticLabel: backLabel,
          onTap: onBack ??
              () {
                if (context.canPop()) context.pop();
              },
        ),
        Expanded(
          child: title == null
              ? const SizedBox.shrink()
              : Semantics(
                  header: true,
                  child: Text(title!, textAlign: TextAlign.center, style: AppText.sectionTitle),
                ),
        ),
        SizedBox(width: 44, child: Align(alignment: Alignment.centerRight, child: trailing)),
      ],
    );
  }
}

class SxSquareIconButton extends StatelessWidget {
  const SxSquareIconButton({super.key, required this.icon, required this.onTap, required this.semanticLabel});

  final IconData icon;
  final VoidCallback? onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.smallTile),
          side: const BorderSide(color: AppColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.smallTile),
          onTap: onTap,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 22, color: AppColors.white)),
        ),
      ),
    );
  }
}
