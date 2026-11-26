import 'package:flutter/widgets.dart';

/// 8 px grid spacing, radii and sizes.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const cardGap = 14.0;
  static const lg = 16.0;
  static const screen = 20.0;
  static const section = 22.0;
  static const xl = 32.0;

  static const screenPadding = EdgeInsets.fromLTRB(screen, screen, screen, 32);
  static const screenPaddingWithNav = EdgeInsets.fromLTRB(screen, screen, screen, 120);
}

abstract final class AppRadius {
  static const chip = 999.0;
  static const smallTile = 14.0;
  static const button = 16.0;
  static const stat = 18.0;
  static const card = 22.0;
  static const largeCard = 26.0;
}

abstract final class AppSizes {
  static const button = 54.0;
  static const compactButton = 44.0;
  static const minTouch = 44.0;
  static const navHeight = 92.0;
  static const fab = 60.0;
  static const iconCircle = 44.0;
}
