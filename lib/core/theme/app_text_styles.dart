import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography scale for THEEKKART.
///
/// One family (Poppins) across the whole app, differentiated by weight and
/// size only. Hierarchy: display → heading → subheading → body → caption →
/// button. Use these instead of building `TextStyle` inline.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _base(
    double size,
    FontWeight weight, {
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.poppins(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // Display – splash, big moments
  static TextStyle get display => _base(30, FontWeight.w700, height: 1.2);

  // Headings
  static TextStyle get h1 => _base(24, FontWeight.w700, height: 1.25);
  static TextStyle get h2 => _base(20, FontWeight.w600, height: 1.3);
  static TextStyle get h3 => _base(17, FontWeight.w600, height: 1.3);

  // Subheading / section label
  static TextStyle get subtitle =>
      _base(15, FontWeight.w600, color: AppColors.inkSecondary);

  // Body
  static TextStyle get body => _base(14, FontWeight.w400, height: 1.45);
  static TextStyle get bodyMedium => _base(14, FontWeight.w500, height: 1.45);
  static TextStyle get bodyStrong => _base(14, FontWeight.w600, height: 1.4);
  static TextStyle get bodySmall =>
      _base(12.5, FontWeight.w400, color: AppColors.inkSecondary, height: 1.4);

  // Caption / helper
  static TextStyle get caption =>
      _base(11.5, FontWeight.w500, color: AppColors.inkMuted, letterSpacing: 0.2);
  static TextStyle get overline => _base(
        11,
        FontWeight.w600,
        color: AppColors.inkMuted,
        letterSpacing: 0.8,
      );

  // Price
  static TextStyle get price => _base(15, FontWeight.w700);
  static TextStyle get priceLarge => _base(20, FontWeight.w700);
  static TextStyle get priceStrike => _base(
        12.5,
        FontWeight.w500,
        color: AppColors.inkMuted,
      ).copyWith(decoration: TextDecoration.lineThrough);

  // Button
  static TextStyle get button =>
      _base(15, FontWeight.w600, color: AppColors.inkOnPrimary, letterSpacing: 0.2);
  static TextStyle get buttonSmall =>
      _base(13, FontWeight.w600, letterSpacing: 0.2);
}
