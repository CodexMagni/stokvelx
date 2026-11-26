import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

const _palette = [AppColors.violet, AppColors.lime, AppColors.emerald, AppColors.amber, AppColors.rose, Color(0xFF60A5FA)];

/// Initials (or photo) in a circle. The colour is stable per name.
class SxAvatar extends StatelessWidget {
  const SxAvatar({super.key, required this.name, this.imageUrl, this.size = 40, this.ring = false, this.label});

  final String name;
  final String? imageUrl;
  final double size;
  final bool ring;

  /// Overrides the initials, e.g. "+15".
  final String? label;

  static String initialsOf(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bg = _palette[name.codeUnits.fold<int>(0, (a, b) => a + b) % _palette.length];
    final darkText = bg == AppColors.lime || bg == AppColors.emerald || bg == AppColors.amber;
    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bg,
        image: imageUrl == null ? null : DecorationImage(image: NetworkImage(imageUrl!), fit: BoxFit.cover),
      ),
      alignment: Alignment.center,
      child: imageUrl == null
          ? Text(
              label ?? initialsOf(name),
              style: AppText.initials.copyWith(fontSize: size * 0.36, color: darkText ? AppColors.obsidian : AppColors.white),
            )
          : null,
    );
    final avatar = !ring
        ? circle
        : Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.lime),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.obsidian),
              child: circle,
            ),
          );
    return Semantics(label: name, image: true, child: ExcludeSemantics(child: avatar));
  }
}

/// Overlapping avatars, e.g. guarantors or group members.
class SxAvatarStack extends StatelessWidget {
  const SxAvatarStack({super.key, required this.names, this.size = 34, this.overlap = 10, this.extraCount = 0});

  final List<String> names;
  final double size;
  final double overlap;
  final int extraCount;

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final n in names) SxAvatar(name: n, size: size),
      if (extraCount > 0) SxAvatar(name: '+$extraCount', label: '+$extraCount', size: size),
    ];
    return SizedBox(
      height: size,
      width: items.isEmpty ? 0 : size + (items.length - 1) * (size - overlap),
      child: Stack(
        children: [
          for (var i = 0; i < items.length; i++) Positioned(left: i * (size - overlap), child: items[i]),
        ],
      ),
    );
  }
}
