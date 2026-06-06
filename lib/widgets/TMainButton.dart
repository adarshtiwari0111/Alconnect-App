import 'package:alconnect/app/theme/app_button_styles.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Reusable pill outlined action button with optional leading icon/image.
class TMainButton extends StatelessWidget {
  const TMainButton({
    super.key,
    this.width = double.infinity,
    this.height = 50,
    this.borderColor,
    this.backgroundColor,
    this.isIcon = false,
    this.iconData,
    this.textColor,
    this.textButton = "SIGN IN WITH GOOGLE",
    required this.onPressed,
    this.iconColor,
  });

  final double? width;
  final double? height;
  final Color? borderColor;
  final Color? backgroundColor;
  final Color? textColor;
  final bool isIcon;
  final IconData? iconData;
  final String textButton;
  final VoidCallback onPressed;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final fg = textColor ?? AppColors.textPrimary;
    final border = borderColor ?? AppColors.border;

    return SizedBox(
      width: width,
      height: height,
      child: OutlinedButton(
        style: AppButtonStyles.pillOutline(
          foregroundColor: fg,
          borderColor: border,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          minimumSize: Size(width == double.infinity ? 64 : 0, height ?? 50),
        ).copyWith(
          backgroundColor: WidgetStateProperty.all(
            backgroundColor ?? Colors.transparent,
          ),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isIcon)
              Icon(iconData, color: iconColor ?? fg, size: 22)
            else
              Image.asset(
                'assets/images/google.png',
                width: 24,
                height: 24,
              ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                textButton,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.textTheme.titleSmall?.copyWith(
                  color: fg,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
