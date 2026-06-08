import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/controllers/splash_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Reusable password field with visibility toggle and match-state support.
class TCustomPasswordField extends StatefulWidget {
  const TCustomPasswordField({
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
    this.obscure = false,
    this.pass = '',
    this.borderColor = AppColors.primary,
    required this.isPass,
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
  final bool obscure;
  final Color borderColor;
  final String pass;
  final bool isPass;

  @override
  State<TCustomPasswordField> createState() => _TCustomPasswordFieldState();
}

class _TCustomPasswordFieldState extends State<TCustomPasswordField> {
  @override
  Widget build(BuildContext context) {
    if (widget.isPass) {
      Get.find<SplashController>().isMatched.value = true;
    }

    return Obx(
      () {
        final matched = Get.find<SplashController>().isMatched.value;
        final focusedBorderColor = matched ? AppColors.primary : AppColors.danger;

        return Padding(
          padding: EdgeInsets.only(
            left: widget.l,
            right: widget.r,
            top: widget.t,
            bottom: widget.b,
          ),
          child: TextField(
            controller: widget.controller,
            obscureText: Get.find<SplashController>().isObscure.value,
            style: AppTextStyles.input(),
            cursorColor: AppColors.primary,
            keyboardType: widget.tit,
            onEditingComplete: () => FocusScope.of(context).nextFocus(),
            onChanged: (val) {
              if (!widget.isPass) {
                Get.find<SplashController>().isMatched.value = false;
                if (val == Get.find<SplashController>().password.value) {
                  Get.find<SplashController>().isMatched.value = true;
                }
              } else {
                Get.find<SplashController>().password.value =
                    widget.controller.text;
              }
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surfaceMuted,
              prefixIcon: widget.icon ??
                  Icon(Icons.key_outlined, color: AppColors.textSecondary),
              suffixIcon: IconButton(
                onPressed: () {
                  Get.find<SplashController>().isObscure.value =
                      !Get.find<SplashController>().isObscure.value;
                },
                icon: Icon(
                  Get.find<SplashController>().isObscure.value
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.textSecondary,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: focusedBorderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide(color: AppColors.border),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide:
                    BorderSide(color: AppColors.error.withValues(alpha: 0.8)),
              ),
              label: Text(widget.label, style: AppTextStyles.label()),
              hintText: widget.hintText,
              hintStyle: AppTextStyles.inputHint(),
            ),
          ),
        );
      },
    );
  }
}
