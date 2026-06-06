import 'package:alconnect/app/theme/app_button_styles.dart';
import 'package:flutter/material.dart';

/// Primary action button — pill outlined style app-wide.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.muted = false,
    this.foregroundColor,
    this.borderColor,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool muted;
  final Color? foregroundColor;
  final Color? borderColor;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final style = muted
        ? AppButtonStyles.pillMuted()
        : AppButtonStyles.pillOutline(
            foregroundColor: foregroundColor,
            borderColor: borderColor,
          );

    const labelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
    );

    Widget button;
    if (icon != null) {
      button = OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        style: style,
        icon: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(icon, size: 18),
        label: Text(label, style: labelStyle),
      );
    } else {
      button = OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label, style: labelStyle),
      );
    }

    if (!expand) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
