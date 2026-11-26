import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum SxTone { success, warning, danger, info, neutral, lime }

extension SxToneColor on SxTone {
  Color get color => switch (this) {
        SxTone.success => AppColors.emerald,
        SxTone.warning => AppColors.amber,
        SxTone.danger => AppColors.rose,
        SxTone.info => AppColors.violet,
        SxTone.neutral => AppColors.muted,
        SxTone.lime => AppColors.lime,
      };
}

class SxPill extends StatelessWidget {
  const SxPill({super.key, required this.label, this.tone = SxTone.neutral, this.icon});

  final String label;
  final SxTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = tone.color;
    final bg = tone == SxTone.neutral ? AppColors.surface2 : AppColors.tint(c);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.chip)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: c), const SizedBox(width: 4)],
          Text(label, style: AppText.pill.copyWith(color: c), maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
