import 'package:alconnect/app/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Shared pill-shaped outlined button styles used across the app.
abstract final class AppButtonStyles {
  static const OutlinedBorder pillShape = StadiumBorder();

  /// Primary outlined pill — transparent fill, brand border (Connect, CTAs).
  static ButtonStyle pillOutline({
    Color? foregroundColor,
    Color? borderColor,
    Color? disabledForegroundColor,
    Color? disabledBorderColor,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
  }) {
    final fg = foregroundColor ?? AppColors.primary;
    final border = borderColor ?? AppColors.primary;
    final disabledFg =
        disabledForegroundColor ?? AppColors.textSecondary.withValues(alpha: 0.5);
    final disabledBorder = disabledBorderColor ?? AppColors.border;

    return ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return disabledFg;
        return fg;
      }),
      backgroundColor: WidgetStateProperty.all(Colors.transparent),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.hovered)) {
          return fg.withValues(alpha: 0.08);
        }
        return null;
      }),
      elevation: WidgetStateProperty.all(0),
      shadowColor: WidgetStateProperty.all(Colors.transparent),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return BorderSide(color: disabledBorder, width: 1.5);
        }
        return BorderSide(color: border, width: 1.5);
      }),
      padding: WidgetStateProperty.all(
        padding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
      minimumSize: WidgetStateProperty.all(minimumSize ?? const Size(64, 44)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: WidgetStateProperty.all(pillShape),
      textStyle: WidgetStateProperty.all(
        const TextStyle(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          fontSize: 14,
        ),
      ),
      iconSize: WidgetStateProperty.all(18),
    );
  }

  /// Muted outlined pill for secondary / inactive actions.
  static ButtonStyle pillMuted({
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
  }) {
    return pillOutline(
      foregroundColor: AppColors.textSecondary,
      borderColor: AppColors.border,
      padding: padding,
      minimumSize: minimumSize,
    );
  }

  /// Compact pill for dense layouts (tabs, cards).
  static ButtonStyle pillCompact({
    required bool isActive,
  }) {
    return pillOutline(
      foregroundColor: isActive ? AppColors.primary : AppColors.textSecondary,
      borderColor: isActive ? AppColors.primary : AppColors.border,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      minimumSize: const Size(0, 36),
    );
  }
}
