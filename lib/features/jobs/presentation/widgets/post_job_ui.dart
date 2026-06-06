import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Theme-aware palette for the create / edit job form.
@immutable
class PostJobColors {
  const PostJobColors({
    required this.scaffoldBackground,
    required this.fieldFill,
    required this.fieldBorder,
    required this.iconButtonBackground,
    required this.pdfUploadFill,
    required this.pdfUploadBorder,
    required this.toggleFill,
  });

  final Color scaffoldBackground;
  final Color fieldFill;
  final Color fieldBorder;
  final Color iconButtonBackground;
  final Color pdfUploadFill;
  final Color pdfUploadBorder;
  final Color toggleFill;

  factory PostJobColors.of(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PostJobColors(
      scaffoldBackground: theme.scaffoldBackgroundColor,
      fieldFill: AppColors.surface,
      fieldBorder: AppColors.border,
      iconButtonBackground: AppColors.surface,
      toggleFill: AppColors.surface,
      pdfUploadFill: AppColors.primary.withValues(alpha: isDark ? 0.14 : 0.06),
      pdfUploadBorder: AppColors.primary.withValues(alpha: isDark ? 0.5 : 0.35),
    );
  }
}

/// Shared styling and fields for the create / edit job flow.
abstract final class PostJobUi {
  static TextStyle labelStyle(BuildContext context) => AppTextStyles.label();

  static TextStyle helperStyle(BuildContext context) => AppTextStyles.helper();

  static TextStyle inputStyle(BuildContext context) => AppTextStyles.input();

  static InputDecoration fieldDecoration(
    BuildContext context, {
    required String hint,
    IconData? icon,
    Widget? suffix,
  }) {
    final colors = PostJobColors.of(context);

    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.inputHint(),
      prefixIcon: icon != null
          ? Icon(icon, size: 22, color: AppColors.textSecondary)
          : null,
      suffixIcon: suffix,
      filled: true,
      fillColor: colors.fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.fieldBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.fieldBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.error.withValues(alpha: 0.8)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.error.withValues(alpha: 0.9)),
      ),
    );
  }
}

class PostJobHeader extends StatelessWidget {
  const PostJobHeader({
    super.key,
    required this.title,
    this.subtitle =
        'Find the right talent by creating a clear job listing.',
    this.onBack,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final colors = PostJobColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: onBack ?? () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back_rounded),
              color: AppColors.textPrimary,
              style: IconButton.styleFrom(
                backgroundColor: colors.iconButtonBackground,
                padding: const EdgeInsets.all(5),
              ),
            ),
            Text(title, style: AppTextStyles.pageTitle()),
          ],
        ),
        // const SizedBox(height: 8),
        
        const SizedBox(height: 6),
        Text(subtitle, style: AuthUi.subtitleStyle()),
        const SizedBox(height: 20),
      ],
    );
  }
}

class PostJobField extends StatelessWidget {
  const PostJobField({
    super.key,
    required this.label,
    required this.child,
    this.helper,
  });

  final String label;
  final Widget child;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: PostJobUi.labelStyle(context)),
        const SizedBox(height: 8),
        child,
        if (helper != null) ...[
          const SizedBox(height: 6),
          Text(helper!, style: PostJobUi.helperStyle(context)),
        ],
        const SizedBox(height: 18),
      ],
    );
  }
}

class PostJobTextFormField extends StatelessWidget {
  const PostJobTextFormField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.suffix,
  });

  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      enabled: enabled,
      readOnly: readOnly,
      onTap: onTap,
      style: PostJobUi.inputStyle(context),
      cursorColor: AppColors.primary,
      decoration: PostJobUi.fieldDecoration(
        context,
        hint: hint,
        icon: icon,
        suffix: suffix,
      ),
    );
  }
}

class PostJobMultilineField extends StatelessWidget {
  const PostJobMultilineField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.maxLength = 500,
    this.validator,
    this.minLines = 4,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final int maxLength;
  final String? Function(String?)? validator;
  final int minLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: null,
      minLines: minLines,
      maxLength: maxLength,
      buildCounter: (
        context, {
        required currentLength,
        required isFocused,
        maxLength,
      }) {
        return Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '$currentLength/$maxLength',
              style: PostJobUi.helperStyle(context),
            ),
          ),
        );
      },
      style: PostJobUi.inputStyle(context),
      cursorColor: AppColors.primary,
      decoration: PostJobUi.fieldDecoration(context, hint: hint, icon: icon),
    );
  }
}

class PostJobDeadlineField extends StatelessWidget {
  const PostJobDeadlineField({
    super.key,
    required this.selectedDate,
    required this.onPick,
    this.enabled = true,
  });

  final DateTime? selectedDate;
  final Future<void> Function() onPick;
  final bool enabled;

  static final _displayFormat = DateFormat('dd MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final label = selectedDate != null
        ? _displayFormat.format(selectedDate!)
        : 'Select a deadline';

    return InkWell(
      onTap: enabled ? () => onPick() : null,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: PostJobUi.fieldDecoration(
          context,
          hint: 'Select a deadline',
          icon: Icons.calendar_today_outlined,
          suffix: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecondary,
          ),
        ),
        child: Text(
          label,
          style: selectedDate != null
              ? PostJobUi.inputStyle(context)
              : AppTextStyles.inputHint(),
        ),
      ),
    );
  }
}

class PostJobWorkTypeToggle extends StatelessWidget {
  const PostJobWorkTypeToggle({
    super.key,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  final String selected;
  final ValueChanged<String> onChanged;
  final bool enabled;

  static const options = ['Remote', 'On-site'];

  @override
  Widget build(BuildContext context) {
    final colors = PostJobColors.of(context);

    return Row(
      children: options.map((option) {
        final isSelected = selected == option;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: option == 'Remote' ? 8 : 0),
            child: Material(
              color: colors.toggleFill,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: enabled ? () => onChanged(option) : null,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : colors.fieldBorder,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    option,
                    style: isSelected
                        ? AppTextStyles.input(
                            color: AppColors.primary,
                          ).copyWith(fontWeight: FontWeight.w600)
                        : PostJobUi.inputStyle(context),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class PostJobPdfUpload extends StatelessWidget {
  const PostJobPdfUpload({
    super.key,
    required this.onPick,
    this.fileName,
    this.existingFileName,
    this.onClear,
    this.enabled = true,
  });

  final VoidCallback onPick;
  final String? fileName;
  final String? existingFileName;
  final VoidCallback? onClear;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = PostJobColors.of(context);
    final displayName = fileName ?? existingFileName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Upload pdf', style: PostJobUi.labelStyle(context)),
        const SizedBox(height: 8),
        Material(
          color: colors.pdfUploadFill,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: enabled ? onPick : null,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colors.pdfUploadBorder,
                  width: 1.2,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 32,
                    color: AppColors.primary.withValues(alpha: 0.9),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Upload PDF',
                    style: AppTextStyles.titleSmall(),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayName ?? 'Drag and drop or choose file',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: PostJobUi.helperStyle(context),
                  ),
                  if (displayName != null && onClear != null) ...[
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: enabled ? onClear : null,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                      ),
                      icon: const Icon(Icons.close, size: 18),
                      label: const Text('Remove file'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }
}

class PostJobSecurityNote extends StatelessWidget {
  const PostJobSecurityNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock_outline,
            size: 14,
            color: AppColors.textSecondary.withValues(alpha: 0.9),
          ),
          const SizedBox(width: 6),
          Text(
            'Your information is secure and encrypted.',
            style: PostJobUi.helperStyle(context),
          ),
        ],
      ),
    );
  }
}
