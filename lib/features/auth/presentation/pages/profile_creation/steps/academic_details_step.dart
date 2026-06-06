import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/models/user/profile_entry_models.dart';
import 'package:flutter/material.dart';

import '../widgets/profile_creation_ui.dart';
import '../widgets/profile_text_field.dart';

class AcademicDetailsStep extends StatelessWidget {
  const AcademicDetailsStep({
    super.key,
    required this.years,
    required this.degreesData,
    required this.educations,
    required this.onEducationChanged,
    required this.onAddEducation,
    required this.onRemoveEducation,
    required this.instituteIdController,
  });

  final List<int> years;
  final Map<String, List<dynamic>> degreesData;
  final List<ProfileEducation> educations;
  final void Function(int index, ProfileEducation value) onEducationChanged;
  final VoidCallback onAddEducation;
  final ValueChanged<int> onRemoveEducation;
  final TextEditingController instituteIdController;

  @override
  Widget build(BuildContext context) {
    final theme = ProfileCreationTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...educations.asMap().entries.map((entry) {
          final index = entry.key;
          final education = entry.value;
          final branches = degreesData[education.degree] ?? const [];
          final degreeValue = degreesData.keys.contains(education.degree)
              ? education.degree
              : null;
          final branchValue = branches
                  .map((branch) => branch.toString())
                  .contains(education.fieldOfStudy)
              ? education.fieldOfStudy
              : null;
          final parsedYears = parseProfileEducationYears(education);
          final startYearValue =
              parsedYears.start != null && years.contains(parsedYears.start)
                  ? parsedYears.start
                  : null;
          final endYearValue =
              parsedYears.end != null && years.contains(parsedYears.end)
                  ? parsedYears.end
                  : null;

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: theme.sectionCardDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileSectionHeader(
                  theme: theme,
                  title: 'Education ${index + 1}',
                  onDelete:
                      educations.length > 1 ? () => onRemoveEducation(index) : null,
                ),
                ProfileTextField(
                  initialValue: education.school,
                  label: 'School / College',
                  keyboardType: TextInputType.text,
                  onChanged: (value) => onEducationChanged(
                    index,
                    education.copyWith(school: value),
                  ),
                ),
                ProfileDropdownField<String>(
                  label: 'Degree',
                  value: degreeValue,
                  items: degreesData.keys
                      .map(
                        (degree) => DropdownMenuItem<String>(
                          value: degree,
                          child: Text(degree, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => onEducationChanged(
                    index,
                    education.copyWith(
                      degree: value ?? '',
                      fieldOfStudy: '',
                    ),
                  ),
                ),
                ProfileDropdownField<String>(
                  label: 'Branch / Field of study',
                  value: branchValue,
                  items: branches
                      .map(
                        (branch) => DropdownMenuItem<String>(
                          value: branch.toString(),
                          child: Text(
                            branch.toString(),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => onEducationChanged(
                    index,
                    education.copyWith(fieldOfStudy: value ?? ''),
                  ),
                  disabledHint: Text(
                    'Select a degree first',
                    style: AppTextStyles.input(color: theme.textSecondary),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: ProfileDropdownField<int>(
                        label: 'Start year',
                        value: startYearValue,
                        items: years
                            .map(
                              (year) => DropdownMenuItem<int>(
                                value: year,
                                child: Text(year.toString()),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => onEducationChanged(
                          index,
                          education.copyWith(startYear: value?.toString() ?? ''),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ProfileDropdownField<int>(
                        label: 'End year',
                        value: endYearValue,
                        items: years
                            .map(
                              (year) => DropdownMenuItem<int>(
                                value: year,
                                child: Text(year.toString()),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => onEducationChanged(
                          index,
                          education.copyWith(endYear: value?.toString() ?? ''),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
        ProfileAddLink(
          label: 'Add another education',
          onPressed: onAddEducation,
        ),
        const SizedBox(height: 8),
        ProfileTextField(
          controller: instituteIdController,
          label: 'Institute ID (optional)',
          keyboardType: TextInputType.text,
        ),
      ],
    );
  }
}
