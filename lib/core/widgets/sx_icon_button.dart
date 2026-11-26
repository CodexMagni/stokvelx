import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Round icon button with an optional lime unread dot.
class SxIconButton extends StatelessWidget {
  const SxIconButton({super.key, required this.icon, required this.onTap, required this.semanticLabel, this.badge = false, this.size = 46});

  final IconData icon;
  final VoidCallback? onTap;
  final String semanticLabel;
  final bool badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: AppColors.surface,
        shape: const CircleBorder(side: BorderSide(color: AppColors.line)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 21, color: AppColors.white),
                if (badge)
                  Positioned(
                    top: size * 0.22,
                    right: size * 0.24,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: AppColors.lime,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surface, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
