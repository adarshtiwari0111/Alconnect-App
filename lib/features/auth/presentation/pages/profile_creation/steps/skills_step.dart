import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

import '../widgets/profile_creation_ui.dart';
import '../widgets/profile_text_field.dart';

class SkillsStep extends StatelessWidget {
  const SkillsStep({
    super.key,
    required this.skillsController,
  });

  final TextEditingController skillsController;

  @override
  Widget build(BuildContext context) {
    final theme = ProfileCreationTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Add skills that highlight your strengths. Separate each skill with a comma.',
          style: AppTextStyles.body(color: theme.textSecondary),
        ),
        const SizedBox(height: 12),
        ProfileTextField(
          controller: skillsController,
          label: 'Skills (comma separated)',
          keyboardType: TextInputType.text,
          maxLines: 3,
        ),
      ],
    );
  }
}
