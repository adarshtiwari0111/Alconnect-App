import 'package:flutter/material.dart';

class AppColors {
  // ---------- Brand colors ----------
  static const Color primary = Color(0xFF7C4DFF);
  static const Color secondary = Color(0xFF22C55E);
  static const Color accent = Color(0xFFFF8A4C);
  static const Color verified = secondary;

  static const Color primaryLight = Color(0xFFB794F4);
  static const Color primarySurface = Color(0xFFEEE6FF);
  static const Color pastelPink = Color(0xFFFCEEF5);
  static const Color softPeach = Color(0xFFFFD8C2);

  static const Color chipPurpleBg = Color(0xFFEEE6FF);
  static const Color chipPurpleText = Color(0xFF6D28D9);
  static const Color chipPinkBg = Color(0xFFFCE7F3);
  static const Color chipPinkText = Color(0xFFBE185D);
  static const Color chipPeachBg = Color(0xFFFFE4D6);
  static const Color chipPeachText = Color(0xFFC2410C);

  // ---------- Light mode surface / text / border ----------
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFFFF9FC);
  static const Color lightBorder = Color(0xFFEEE6F7);
  static const Color lightTextPrimary = Color(0xFF1E1B4B);
  static const Color lightTextSecondary = Color(0xFF6B7280);
  static const Color lightError = Color(0xFFF44336);

  // ---------- Dark mode surface / text / border ----------
  static const Color darkSurface = Color(0xFF0B1220);
  static const Color darkSurfaceMuted = Color(0xFF111827);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkError = Color(0xFFF87171);

  // ---------- Utility colors ----------
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color transparent = Colors.transparent;
  static const Color black12 = Color(0x1F000000);
  static const Color black38 = Color(0x61000000);
  static const Color black45 = Color(0x73000000);
  static const Color black54 = Color(0x8A000000);
  static const Color black87 = Color(0xDD000000);

  // ---------- Grey palette ----------
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);

  // ---------- Info / link (blue) ----------
  static const Color info = Color(0xFF2196F3);
  static const Color infoLight = Color(0xFF90CAF9);
  static const Color infoBackground = Color(0xFFE3F2FD);
  static const Color infoText = Color(0xFF0D47A1);

  // ---------- Online / success ----------
  static const Color online = Color(0xFF4CAF50);
  static const Color success = Color(0xFF00D67C);
  static const Color successBackground = Color(0xFFE8F5E9);
  static const Color successText = Color(0xFF1B5E20);

  // ---------- Warning (orange) ----------
  static const Color warning = Color(0xFFFF9800);

  // ---------- Danger / error (red) ----------
  static const Color danger = Color(0xFFF44336);
  static const Color dangerLight = Color(0xFFE57373);
  static const Color errorBackground = Color(0xFFFFEBEE);
  static const Color errorText = Color(0xFFB71C1C);

  // ---------- Reaction badge backgrounds ----------
  static const Color reactionLike = Color(0xFF90CAF9);
  static const Color reactionLove = Color(0xFFEF9A9A);
  static const Color reactionInsightful = Color(0xFFA5D6A7);
  static const Color reactionAmber = Color(0xFFFFE082);
  static const Color reactionAmberDark = Color(0xFFFFB300);

  // ---------- Chat bubble colors ----------
  static const Color chatSentBubble = Color(0xFFDCF8C6);
  static const Color chatReceivedBubble = Color(0xFFEAF2FF);
  static const Color chatReceivedBubbleAccent = Color(0xFFD5E4FF);
  static const Color chatReceivedMeta = Color(0xFF475569);

  // ---------- Profile / network card cover palette ----------
  static const Color profileCoverBg = Color(0xFF86A3B0);
  static const Color profileCoverBgLight = Color(0xFFB0C4CD);

  // ---------- Skill tag palette (explore screen) ----------
  static const Color skillBlue = Color(0xFF3B82F6);
  static const Color skillOrange = Color(0xFFF97316);
  static const Color skillPurple = Color(0xFF8B5CF6);

  // ---------- Accent gradient colors (profile creation) ----------
  static const Color indigoAccent = Color(0xFF536DFE);
  static const Color blueAccent = Color(0xFF448AFF);

  // ---------- Adaptive (dark / light) helpers ----------
  /// Prefer [Theme.of(context).brightness] in widgets; this mirrors system theme.
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static bool get _isDarkMode =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
      Brightness.dark;

  static Color get surface => _isDarkMode ? darkSurface : lightSurface;
  static Color get surfaceMuted =>
      _isDarkMode ? darkSurfaceMuted : lightSurfaceMuted;
  static Color get border => _isDarkMode ? darkBorder : lightBorder;
  static Color get textPrimary =>
      _isDarkMode ? darkTextPrimary : lightTextPrimary;
  static Color get textSecondary =>
      _isDarkMode ? darkTextSecondary : lightTextSecondary;
  static Color get error => _isDarkMode ? darkError : lightError;
}
