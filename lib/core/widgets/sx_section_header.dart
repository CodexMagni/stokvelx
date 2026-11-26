import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import 'sx_button.dart';

class SxSectionHeader extends StatelessWidget {
  const SxSectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Semantics(header: true, child: Text(title, style: AppText.sectionTitle))),
        if (actionLabel != null) SxLinkButton(label: actionLabel!, onPressed: onAction),
      ],
    );
  }
}

/// Small uppercase group label inside lists, e.g. TODAY.
class SxOverline extends StatelessWidget {
  const SxOverline(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: color == null ? AppText.overline : AppText.overline.copyWith(color: color));
}
