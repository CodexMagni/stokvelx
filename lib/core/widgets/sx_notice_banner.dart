import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'sx_icons.dart';
import 'sx_pill.dart';

/// Tinted notice. [boldPhrase], if it appears in [message], is shown bold.
class SxNoticeBanner extends StatelessWidget {
  const SxNoticeBanner({super.key, required this.message, this.boldPhrase, this.tone = SxTone.info, this.icon});

  final String message;
  final String? boldPhrase;
  final SxTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = tone.color;
    final base = AppText.caption.copyWith(color: AppColors.softText);
    final spans = <TextSpan>[];
    final i = boldPhrase == null ? -1 : message.indexOf(boldPhrase!);
    if (i < 0) {
      spans.add(TextSpan(text: message));
    } else {
      spans
        ..add(TextSpan(text: message.substring(0, i)))
        ..add(TextSpan(text: boldPhrase, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.white)))
        ..add(TextSpan(text: message.substring(i + boldPhrase!.length)));
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.tint(c, 0.1),
        borderRadius: BorderRadius.circular(AppRadius.smallTile),
        border: tone == SxTone.warning ? Border.all(color: c.withValues(alpha: 0.35)) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? (tone == SxTone.warning ? SxIcons.warning : SxIcons.shield), size: 18, color: c),
          const SizedBox(width: 10),
          Expanded(child: Text.rich(TextSpan(children: spans), style: base)),
        ],
      ),
    );
  }
}
