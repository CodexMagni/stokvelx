import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Type scale. Plus Jakarta Sans for headings and amounts, DM Sans for text,
/// JetBrains Mono for references, hashes and the join code.
abstract final class AppText {
  static const _tabular = [FontFeature.tabularFigures()];

  /// Tests turn this off so no fonts are fetched over the network.
  static bool useGoogleFonts = true;

  static TextStyle _font(String family, TextStyle base) {
    if (!useGoogleFonts) return base.copyWith(fontFamily: family);
    return switch (family) {
      'Plus Jakarta Sans' => GoogleFonts.plusJakartaSans(textStyle: base),
      'JetBrains Mono' => GoogleFonts.jetBrainsMono(textStyle: base),
      _ => GoogleFonts.dmSans(textStyle: base),
    };
  }

  static TextStyle _jakarta(double size, FontWeight w, {Color color = AppColors.white, double? spacing}) => _font(
        'Plus Jakarta Sans',
        TextStyle(fontSize: size, fontWeight: w, color: color, letterSpacing: spacing, fontFeatures: _tabular),
      );

  static TextStyle _dm(double size, FontWeight w, {Color color = AppColors.white, double? spacing, double? height}) =>
      _font('DM Sans', TextStyle(fontSize: size, fontWeight: w, color: color, letterSpacing: spacing, height: height));

  static TextStyle displayAmount([double size = 34]) => _jakarta(size, FontWeight.w800, spacing: -0.02 * size);
  static TextStyle headline([double size = 32]) => _font(
        'Plus Jakarta Sans',
        TextStyle(fontSize: size, fontWeight: FontWeight.w800, color: AppColors.white, height: 1.12, letterSpacing: -0.02 * size),
      );
  static TextStyle get screenTitle => _jakarta(26, FontWeight.w800);
  static TextStyle get sectionTitle => _jakarta(18, FontWeight.w700);
  static TextStyle get cardTitle => _jakarta(15, FontWeight.w700);
  static TextStyle get button => _jakarta(15, FontWeight.w700);
  static TextStyle get buttonCompact => _jakarta(13.5, FontWeight.w700);
  static TextStyle get statValue => _jakarta(17, FontWeight.w700);
  static TextStyle get amount => _jakarta(15, FontWeight.w700);
  static TextStyle get initials => _jakarta(14, FontWeight.w700);

  static TextStyle get body => _dm(15, FontWeight.w400, color: AppColors.softText, height: 1.5);
  static TextStyle get bodyStrong => _dm(15, FontWeight.w600);
  static TextStyle get bodySmall => _dm(14, FontWeight.w400, color: AppColors.softText, height: 1.45);
  static TextStyle get label => _dm(13, FontWeight.w600, color: AppColors.labelText);
  static TextStyle get caption => _dm(12.5, FontWeight.w400, color: AppColors.muted, height: 1.45);
  static TextStyle get small => _dm(12, FontWeight.w400, color: AppColors.muted);
  static TextStyle get navLabel => _dm(11, FontWeight.w500, color: AppColors.muted);
  static TextStyle get pill => _dm(11, FontWeight.w600);
  static TextStyle get overline => _dm(11, FontWeight.w600, color: AppColors.muted, spacing: 0.88);
  static TextStyle get tagline => _dm(10.5, FontWeight.w500, color: AppColors.muted, spacing: 2.7);

  static TextStyle mono([double size = 12.5, Color color = AppColors.muted]) => _font(
        'JetBrains Mono',
        TextStyle(fontSize: size, fontWeight: FontWeight.w500, color: color, fontFeatures: _tabular),
      );
}
