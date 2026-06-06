import 'package:flutter/material.dart';

import 'profile_creation_ui.dart';

class ProfileTextField extends StatelessWidget {
  const ProfileTextField({
    super.key,
    this.controller,
    this.initialValue,
    required this.label,
    required this.keyboardType,
    this.isEnabled = true,
    this.onEditingComplete,
    this.onChanged,
    this.maxLines = 1,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String label;
  final TextInputType keyboardType;
  final bool isEnabled;
  final VoidCallback? onEditingComplete;
  final ValueChanged<String>? onChanged;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = ProfileCreationTheme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: TextFormField(
        controller: controller,
        initialValue: controller == null ? initialValue : null,
        keyboardType: keyboardType,
        onEditingComplete: onEditingComplete ??
            () {
              FocusScope.of(context).nextFocus();
            },
        onChanged: onChanged,
        maxLines: maxLines,
        style: theme.fieldStyle,
        decoration: theme.inputDecoration(label),
        enabled: isEnabled,
      ),
    );
  }
}
