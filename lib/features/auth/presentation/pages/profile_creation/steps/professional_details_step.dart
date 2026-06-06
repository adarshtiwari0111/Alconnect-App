import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/models/user/profile_entry_models.dart';
import 'package:flutter/material.dart';

import '../widgets/profile_creation_ui.dart';
import '../widgets/profile_text_field.dart';

class ProfessionalDetailsStep extends StatelessWidget {
  const ProfessionalDetailsStep({
    super.key,
    required this.experiences,
    required this.onExperienceChanged,
    required this.onAddExperience,
    required this.onRemoveExperience,
    required this.linkedinController,
  });

  final List<ProfileExperience> experiences;
  final void Function(int index, ProfileExperience value) onExperienceChanged;
  final VoidCallback onAddExperience;
  final ValueChanged<int> onRemoveExperience;
  final TextEditingController linkedinController;

  @override
  Widget build(BuildContext context) {
    final theme = ProfileCreationTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...experiences.asMap().entries.map((entry) {
          final index = entry.key;
          final experience = entry.value;

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: theme.sectionCardDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileSectionHeader(
                  theme: theme,
                  title: 'Experience ${index + 1}',
                  onDelete: experiences.length > 1
                      ? () => onRemoveExperience(index)
                      : null,
                ),
                ProfileTextField(
                  initialValue: experience.title,
                  label: 'Job title',
                  keyboardType: TextInputType.text,
                  onChanged: (value) => onExperienceChanged(
                    index,
                    experience.copyWith(title: value),
                  ),
                ),
                ProfileTextField(
                  initialValue: experience.company,
                  label: 'Company',
                  keyboardType: TextInputType.text,
                  onChanged: (value) => onExperienceChanged(
                    index,
                    experience.copyWith(company: value),
                  ),
                ),
                ProfileTextField(
                  initialValue: experience.employmentType,
                  label: 'Employment type',
                  keyboardType: TextInputType.text,
                  onChanged: (value) => onExperienceChanged(
                    index,
                    experience.copyWith(employmentType: value),
                  ),
                ),
                ProfileTextField(
                  initialValue: experience.location,
                  label: 'Location',
                  keyboardType: TextInputType.text,
                  onChanged: (value) => onExperienceChanged(
                    index,
                    experience.copyWith(location: value),
                  ),
                ),
                ProfileTextField(
                  initialValue: experience.startDate,
                  label: 'Start date (e.g. Jan 2022)',
                  keyboardType: TextInputType.datetime,
                  onChanged: (value) => onExperienceChanged(
                    index,
                    experience.copyWith(startDate: value),
                  ),
                ),
                ProfileTextField(
                  initialValue: experience.endDate,
                  label: 'End date',
                  keyboardType: TextInputType.datetime,
                  isEnabled: !experience.isCurrent,
                  onChanged: (value) => onExperienceChanged(
                    index,
                    experience.copyWith(endDate: value),
                  ),
                ),
                CheckboxListTile(
                  value: experience.isCurrent,
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.primary,
                  checkColor: AppColors.white,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    'I currently work here',
                    style: AppTextStyles.body(color: theme.textPrimary),
                  ),
                  onChanged: (value) => onExperienceChanged(
                    index,
                    experience.copyWith(
                      isCurrent: value ?? false,
                      endDate: value == true ? '' : experience.endDate,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        ProfileAddLink(
          label: 'Add another experience',
          onPressed: onAddExperience,
        ),
        const SizedBox(height: 8),
        ProfileTextField(
          controller: linkedinController,
          label: 'LinkedIn profile URL (optional)',
          keyboardType: TextInputType.url,
        ),
      ],
    );
  }
}
