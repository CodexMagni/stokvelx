import 'package:flutter/material.dart';

/// StokvelX colour tokens. Screen widgets never use raw hex values.
abstract final class AppColors {
  static const obsidian = Color(0xFF0B0B10);
  static const surface = Color(0xFF12121A);
  static const surface2 = Color(0xFF181824);
  static const violet = Color(0xFF7C5CFF);
  static const violetStart = Color(0xFF6142F5);
  static const violetEnd = Color(0xFF987CFF);
  static const lime = Color(0xFFB8E92D);
  static const emerald = Color(0xFF34D399);
  static const rose = Color(0xFFFB7185);
  static const amber = Color(0xFFFBBF24);
  static const white = Color(0xFFFFFFFF);
  static const muted = Color(0xFF92929F);
  static const softText = Color(0xFFD6D6DE);
  static const labelText = Color(0xFFC9C9D3);
  static const bodySoft = Color(0xFFB4B4C0);
  static const line = Color(0x12FFFFFF); // white at 7%
  static const ghostBorder = Color(0x2EFFFFFF); // white at 18%
  static const peekCard = Color(0xFF2A2A3A);
  static const dotInactive = Color(0xFF3A3A4A);

  static const violetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violetStart, violetEnd],
  );

  /// Status colour at 12% opacity, used behind icons and pills.
  static Color tint(Color c, [double opacity = 0.12]) => c.withValues(alpha: opacity);
}
