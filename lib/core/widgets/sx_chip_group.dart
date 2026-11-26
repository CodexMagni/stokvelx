import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Equal-width selectable chips (amounts, loan periods, filters).
class SxChipGroup<T> extends StatelessWidget {
  const SxChipGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.labelOf,
    this.equalWidth = true,
    this.semanticLabel,
  });

  final List<T> options;
  final T? selected;
  final ValueChanged<T> onChanged;
  final String Function(T) labelOf;
  final bool equalWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget chip(T o) {
      final on = o == selected;
      return Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? AppColors.violet.withValues(alpha: 0.16) : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(equalWidth ? 13 : 999),
            side: BorderSide(color: on ? AppColors.violet : AppColors.line),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(equalWidth ? 13 : 999),
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(o);
            },
            child: Container(
              height: 44,
              padding: EdgeInsets.symmetric(horizontal: equalWidth ? 4 : 14),
              alignment: Alignment.center,
              child: Text(labelOf(o), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.label.copyWith(color: AppColors.white, fontSize: 13.5)),
            ),
          ),
        ),
      );
    }

    if (!equalWidth) {
      return Semantics(
        label: semanticLabel,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [for (final o in options) Padding(padding: const EdgeInsets.only(right: 8), child: chip(o))]),
        ),
      );
    }
    return Semantics(
      label: semanticLabel,
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(child: chip(options[i])),
          ],
        ],
      ),
    );
  }
}
