import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

/// The V/X mark (violet "v" over lime upside-down "v").
class SxMark extends StatelessWidget {
  const SxMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/brand/mark.svg', width: size, height: size * 106 / 116, semanticsLabel: 'StokvelX');
}

/// The mark inside its rounded app-icon tile.
class SxAppIconTile extends StatelessWidget {
  const SxAppIconTile({super.key, this.size = 116});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(size * 0.276),
        border: Border.all(color: AppColors.violet.withValues(alpha: 0.35)),
      ),
      alignment: Alignment.center,
      child: SxMark(size: size * 0.57),
    );
  }
}

class SxWordmark extends StatelessWidget {
  const SxWordmark({super.key, this.width = 236});

  final double width;

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/brand/wordmark.svg', width: width, semanticsLabel: 'StokvelX');
}

/// Ndebele-inspired band, only used along the bottom of the splash screen.
class SxHeritagePattern extends StatelessWidget {
  const SxHeritagePattern({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Opacity(
          opacity: 0.22,
          child: SvgPicture.asset('assets/brand/heritage_pattern.svg', height: 72, fit: BoxFit.cover, width: double.infinity),
        ),
      );
}
