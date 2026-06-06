import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

import '../widgets/profile_creation_ui.dart';
import '../widgets/profile_text_field.dart';

class ProfileSetupStep extends StatelessWidget {
  const ProfileSetupStep({
    super.key,
    required this.headlineController,
    required this.mobileController,
    required this.countries,
    required this.states,
    required this.cities,
    required this.selectedCountry,
    required this.selectedState,
    required this.selectedCity,
    required this.onCountryChanged,
    required this.onStateChanged,
    required this.onCityChanged,
  });

  final TextEditingController headlineController;
  final TextEditingController mobileController;
  final List<String> countries;
  final List<String> states;
  final List<String> cities;
  final String? selectedCountry;
  final String? selectedState;
  final String? selectedCity;
  final ValueChanged<String?> onCountryChanged;
  final ValueChanged<String?> onStateChanged;
  final ValueChanged<String?> onCityChanged;

  @override
  Widget build(BuildContext context) {
    final theme = ProfileCreationTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileTextField(
          controller: headlineController,
          label: 'Headline (e.g., Developer at XYZ)',
          keyboardType: TextInputType.text,
        ),
        const SizedBox(height: 12),
        ProfileTextField(
          controller: mobileController,
          label: 'Mobile Number',
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 12),
        ProfileDropdownField<String>(
          label: 'Country',
          value: selectedCountry,
          items: countries
              .map(
                (country) => DropdownMenuItem<String>(
                  value: country,
                  child: Text(country, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: onCountryChanged,
        ),
        const SizedBox(height: 12),
        ProfileDropdownField<String>(
          label: 'State',
          value: selectedState,
          items: states
              .map(
                (state) => DropdownMenuItem<String>(
                  value: state,
                  child: Text(state, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: onStateChanged,
          disabledHint: Text(
            'Select a country first',
            style: AppTextStyles.input(color: theme.textSecondary),
          ),
        ),
        const SizedBox(height: 12),
        ProfileDropdownField<String>(
          label: 'City',
          value: selectedCity,
          items: cities
              .map(
                (city) => DropdownMenuItem<String>(
                  value: city,
                  child: Text(city, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: onCityChanged,
          disabledHint: Text(
            'Select a state first',
            style: AppTextStyles.input(color: theme.textSecondary),
          ),
        ),
      ],
    );
  }
}
