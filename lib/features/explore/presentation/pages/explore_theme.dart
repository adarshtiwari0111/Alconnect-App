import 'package:alconnect/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

@immutable
class ExploreTheme {
  const ExploreTheme({
    required this.isDark,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
  });

  factory ExploreTheme.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ExploreTheme(
      isDark: isDark,
      surface: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      surfaceMuted:
          isDark ? AppColors.darkSurfaceMuted : AppColors.lightSurfaceMuted,
      textPrimary:
          isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
      textSecondary:
          isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      border: isDark ? AppColors.darkBorder : AppColors.lightBorder,
    );
  }

  final bool isDark;
  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
}
