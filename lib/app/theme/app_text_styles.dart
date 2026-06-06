import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Single source of truth for app typography.
///
/// Change [fontFamily] or sizes here to update text across the app.
/// Feature code should use semantic getters ([label], [body], …) or [style],
/// not [GoogleFonts] directly.
abstract final class AppTextStyles {
  /// Font family name — wired into [AppTheme] and all text styles below.
  static String? get fontFamily => GoogleFonts.poppins().fontFamily;

  // ── Scale (adjust once) ───────────────────────────────────────────────
  static const double displaySize = 30;
  static const double pageTitleSize = 26;
  static const double titleLargeSize = 22;
  static const double titleMediumSize = 18;
  static const double titleSmallSize = 16;
  static const double bodyLargeSize = 16;
  static const double bodySize = 14;
  static const double inputSize = 16;
  static const double labelSize = 15;
  static const double helperSize = 12;
  static const double buttonSize = 18;
  static const double chipSize = 13;

  /// Low-level builder — only place that calls [GoogleFonts.poppins].
  static TextStyle style({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Escape hatch when no semantic style fits. Prefer [style] or getters below.
  static TextStyle poppins({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
  }) =>
      style(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  // ── Semantic styles ───────────────────────────────────────────────────

  static TextStyle displayTitle({Color? color}) => style(
        fontSize: displaySize,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
        height: 1.2,
        letterSpacing: -0.3,
      );

  static TextStyle pageTitle({Color? color}) => style(
        fontSize: pageTitleSize,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
        height: 1.2,
        letterSpacing: -0.3,
      );

  static TextStyle titleLarge({Color? color}) => style(
        fontSize: titleLargeSize,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle titleMedium({Color? color}) => style(
        fontSize: titleMediumSize,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle titleSmall({Color? color}) => style(
        fontSize: titleSmallSize,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle subtitle({Color? color}) => style(
        fontSize: bodyLargeSize,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textSecondary,
        height: 1.35,
      );

  static TextStyle label({Color? color}) => style(
        fontSize: labelSize,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle bodyLarge({Color? color}) => style(
        fontSize: bodyLargeSize,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle body({Color? color}) => style(
        fontSize: bodySize,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle bodyBold({Color? color}) => style(
        fontSize: bodySize,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle helper({Color? color}) => style(
        fontSize: helperSize,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textSecondary,
        height: 1.35,
      );

  static TextStyle hint({Color? color}) => style(
        fontSize: bodySize,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textSecondary.withValues(alpha: 0.85),
      );

  /// Text inside form fields (typed value).
  static TextStyle input({Color? color}) => style(
        fontSize: inputSize,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textPrimary,
        height: 1.35,
      );

  /// Placeholder text inside form fields.
  static TextStyle inputHint({Color? color}) => style(
        fontSize: inputSize,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textSecondary.withValues(alpha: 0.85),
        height: 1.35,
      );

  static TextStyle button({Color? color}) => style(
        fontSize: buttonSize,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.white,
        letterSpacing: 0.3,
      );

  static TextStyle buttonOutlined({Color? color}) => style(
        fontSize: titleSmallSize,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle link({Color? color}) => style(
        fontSize: bodyLargeSize,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.primary,
      );

  static TextStyle chip({Color? color}) => style(
        fontSize: chipSize,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.textSecondary,
      );

  static TextStyle tag({Color? color}) => style(
        fontSize: bodySize,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.primary,
      );

  // ── Material text theme ───────────────────────────────────────────────

  static TextTheme get textTheme {
    return GoogleFonts.poppinsTextTheme().copyWith(
      headlineSmall: titleLarge(),
      titleLarge: titleLarge(),
      titleMedium: titleMedium(),
      titleSmall: titleSmall(),
      bodyLarge: bodyLarge(),
      bodyMedium: body(),
      bodySmall: helper(),
    );
  }

  // ── Domain-specific (posts feed) ──────────────────────────────────────

  static TextStyle get postAuthor => titleSmall();

  static TextStyle get postDescription => bodyLarge();

  static TextStyle get postMeta => helper();

  static TextStyle get postTag => tag();
}
