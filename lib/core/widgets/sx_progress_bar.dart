import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class SxProgressBar extends StatelessWidget {
  const SxProgressBar({super.key, required this.value, this.color = AppColors.violet, this.track = AppColors.surface2, this.height = 8, this.semanticsLabel});

  final double value;
  final Color color;
  final Color track;
  final double height;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticsLabel,
      value: '${(v * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: track)),
              FractionallySizedBox(
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height / 2)),
                  child: SizedBox(height: height),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One bar split into coloured segments (vote results).
class SxSegmentedBar extends StatelessWidget {
  const SxSegmentedBar({super.key, required this.segments, this.height = 12});

  /// (flex weight, colour). Zero weights are skipped.
  final List<(int, Color)> segments;
  final double height;

  @override
  Widget build(BuildContext context) {
    final visible = segments.where((s) => s.$1 > 0).toList();
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            for (var i = 0; i < visible.length; i++) ...[
              if (i > 0) const SizedBox(width: 3),
              Expanded(flex: visible[i].$1, child: ColoredBox(color: visible[i].$2)),
            ],
          ],
        ),
      ),
    );
  }
}
