import 'package:alconnect/app/theme/app_button_styles.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Theme-aware colors for profile creation / edit flow.
@immutable
class ProfileCreationTheme {
  const ProfileCreationTheme({
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
  });

  factory ProfileCreationTheme.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ProfileCreationTheme(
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

  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;

  InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppTextStyles.label(color: textSecondary),
      filled: true,
      fillColor: surfaceMuted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border.withValues(alpha: 0.7)),
      ),
    );
  }

  TextStyle get fieldStyle => AppTextStyles.input(color: textPrimary);

  BoxDecoration get sectionCardDecoration => BoxDecoration(
        color: surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      );
}

const profileCreationStepTitles = [
  'Basic Info',
  'Profile Setup',
  'Education',
  'Experience',
  'Skills',
];

class ProfileCreationStepIndicator extends StatelessWidget {
  const ProfileCreationStepIndicator({
    super.key,
    required this.theme,
    required this.currentStep,
    required this.totalSteps,
  });

  final ProfileCreationTheme theme;
  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: List.generate(totalSteps, (index) {
            final isActive = index <= currentStep;
            final isCurrent = index == currentStep;
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: index < totalSteps - 1 ? 6 : 0),
                height: 4,
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : theme.border,
                  borderRadius: BorderRadius.circular(99),
                ),
                foregroundDecoration: isCurrent
                    ? BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            blurRadius: 6,
                          ),
                        ],
                      )
                    : null,
              ),
            );
          }),
        ),
        const SizedBox(height: 10),
        Text(
          'Step ${currentStep + 1} of $totalSteps · ${profileCreationStepTitles[currentStep]}',
          style: AppTextStyles.helper(color: theme.textSecondary),
        ),
      ],
    );
  }
}

class ProfileCreationNavBar extends StatelessWidget {
  const ProfileCreationNavBar({
    super.key,
    required this.theme,
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
    required this.onNext,
  });

  final ProfileCreationTheme theme;
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final isLast = currentStep >= totalSteps - 1;
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: theme.surface,
        border: Border(top: BorderSide(color: theme.border)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.black12,
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (currentStep > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: onBack,
                style: AppButtonStyles.pillOutline(
                  foregroundColor: theme.textPrimary,
                  borderColor: theme.border,
                ),
                child: const Text('Back'),
              ),
            ),
          if (currentStep > 0) const SizedBox(width: 12),
          Expanded(
            flex: currentStep > 0 ? 1 : 1,
            child: FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                minimumSize: const Size.fromHeight(48),
                shape: const StadiumBorder(),
                textStyle: AppTextStyles.button(),
              ),
              child: Text(isLast ? 'Save profile' : 'Continue'),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileDropdownField<T> extends StatelessWidget {
  const ProfileDropdownField({
    super.key,
    required this.label,
    required this.items,
    this.value,
    this.onChanged,
    this.disabledHint,
  });

  final String label;
  final List<DropdownMenuItem<T>> items;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final Widget? disabledHint;

  @override
  Widget build(BuildContext context) {
    final theme = ProfileCreationTheme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: DropdownButtonFormField<T>(
        key: ValueKey('$label-$value'),
        dropdownColor: theme.surface,
        isExpanded: true,
        initialValue: value,
        items: items,
        onChanged: onChanged,
        style: theme.fieldStyle,
        decoration: theme.inputDecoration(label),
        disabledHint: disabledHint,
      ),
    );
  }
}

class ProfileAddLink extends StatelessWidget {
  const ProfileAddLink({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        ),
        icon: const Icon(Icons.add_circle_outline, size: 20),
        label: Text(label, style: AppTextStyles.label(color: AppColors.primary)),
      ),
    );
  }
}

class ProfileSectionHeader extends StatelessWidget {
  const ProfileSectionHeader({
    super.key,
    required this.theme,
    required this.title,
    this.onDelete,
  });

  final ProfileCreationTheme theme;
  final String title;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.titleSmall(color: theme.textPrimary),
          ),
        ),
        if (onDelete != null)
          IconButton(
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline, color: AppColors.error, size: 20),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}
