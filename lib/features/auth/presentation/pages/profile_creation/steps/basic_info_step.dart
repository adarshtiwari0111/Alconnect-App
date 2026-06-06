import 'package:flutter/material.dart';

import '../widgets/profile_text_field.dart';

class BasicInfoStep extends StatelessWidget {
  const BasicInfoStep({
    super.key,
    required this.nameController,
    required this.emailController,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ProfileTextField(
          controller: nameController,
          label: 'Full Name',
          keyboardType: TextInputType.text,
        ),
        const SizedBox(height: 10),
        ProfileTextField(
          controller: emailController,
          label: 'Email Address',
          keyboardType: TextInputType.emailAddress,
          isEnabled: false,
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}
