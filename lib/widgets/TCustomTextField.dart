import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Reusable text field wrapper aligned with current design styles.
class TCustomTextField extends StatelessWidget {
  const TCustomTextField({
    super.key,
    this.icon,
    this.label = 'Email',
    this.hintText = 'Enter email',
    this.l = 18,
    this.r = 18,
    this.t = 15,
    this.b = 24,
    this.tit = TextInputType.text,
    required this.controller,
  });

  final Icon? icon;
  final String label;
  final String hintText;
  final double l;
  final double r;
  final double t;
  final double b;
  final TextInputType tit;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: l, right: r, top: t, bottom: b),
      child: TextField(
        controller: controller,
        keyboardType: tit,
        style: AppTextStyles.input(),
        cursorColor: AppColors.primary,
        onEditingComplete: () => FocusScope.of(context).nextFocus(),
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.surfaceMuted,
          prefixIcon: icon ??
              Icon(Icons.key_outlined, color: AppColors.textSecondary),
          label: Text(label, style: AppTextStyles.label()),
          hintText: hintText,
          hintStyle: AppTextStyles.inputHint(),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: AppColors.border),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: AppColors.error.withValues(alpha: 0.8)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: AppColors.error),
          ),
        ),
      ),
    );
  }
}
