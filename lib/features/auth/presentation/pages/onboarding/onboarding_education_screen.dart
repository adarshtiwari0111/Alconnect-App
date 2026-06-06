import 'dart:convert';

import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/utils/mnit_eligibility.dart';
import 'package:alconnect/features/auth/presentation/controllers/auth_signup_controller.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class OnboardingEducationScreen extends StatefulWidget {
  const OnboardingEducationScreen({super.key});

  @override
  State<OnboardingEducationScreen> createState() =>
      _OnboardingEducationScreenState();
}

class _OnboardingEducationScreenState extends State<OnboardingEducationScreen> {
  Map<String, List<dynamic>> _degreesData = {};
  List<String> _branches = [];
  List<int> _years = [];
  String? _degree;
  String? _branch;
  int? _batchStart;
  int? _batchEnd;

  late final AuthSignupController _draft;

  String get _role => MnitEligibility.normalizeRole(_draft.roleName.value);

  bool get _requiresMnitEducation =>
      MnitEligibility.requiresMnitEducation(_role);

  @override
  void initState() {
    super.initState();
    _draft = Get.find<AuthSignupController>();
    _degree = _draft.degree.value;
    _branch = _draft.specialization.value;
    _batchStart = _draft.batchStart.value;
    _batchEnd = _draft.batchEnd.value;
    final currentYear = DateTime.now().year;
    _years = List.generate(currentYear + 4 - 1960 + 1, (i) => 1960 + i)
        .reversed
        .toList();
    _loadDegrees();
  }

  Future<void> _loadDegrees() async {
    try {
      final raw = await rootBundle.loadString('assets/data/degree_branch.json');
      final jsonData = json.decode(raw) as Map<String, dynamic>;
      setState(() {
        _degreesData = Map<String, List<dynamic>>.from(jsonData['degrees']);
      });
      if (_degree != null) {
        _branches = _degreesData[_degree]
                ?.map((e) => e.toString())
                .toList() ??
            [];
      }
    } catch (_) {
      Get.snackbar('Education', 'Could not load degree list',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _saveAndNext() {
    if (_requiresMnitEducation) {
      if (_degree == null ||
          _branch == null ||
          _batchStart == null ||
          _batchEnd == null) {
        Get.snackbar(
          'Education',
          'Please complete degree, specialization, and batch years.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final batchLabel = _batchStart != null && _batchEnd != null
          ? '$_batchStart–$_batchEnd'
          : _batchEnd?.toString();

      final error = MnitEligibility.validateMnitEducationForRole(
        _role,
        school: MnitEligibility.mnitSchoolName,
        endYear: batchLabel,
        batchEnd: _batchEnd,
        degree: _degree,
        fieldOfStudy: _branch,
      );
      if (error != null) {
        Get.snackbar('Education', error, snackPosition: SnackPosition.BOTTOM);
        return;
      }
    }

    _draft.degree.value = _degree;
    _draft.specialization.value = _branch;
    _draft.batchStart.value = _batchStart;
    _draft.batchEnd.value = _batchEnd;
    Get.toNamed(AppRoutes.onboardingProfessional);
  }

  void _skip() {
    if (_requiresMnitEducation) {
      Get.snackbar(
        'Education',
        'MNIT education details are required for your role.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    _draft.degree.value = null;
    _draft.specialization.value = null;
    _draft.batchStart.value = null;
    _draft.batchEnd.value = null;
    Get.toNamed(AppRoutes.onboardingProfessional);
  }

  @override
  Widget build(BuildContext context) {
    return AuthFigmaCardScaffold(
      onBack: () => Get.back(),
      showSkip: !_requiresMnitEducation,
      onSkip: _skip,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthPageTitle(
            title: 'Education',
            subtitle: _requiresMnitEducation
                ? 'MNIT Jaipur — degree and batch details are required'
                : 'Share your degree and batch details',
          ),
          if (_requiresMnitEducation)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius:
                      BorderRadius.circular(AuthFigmaUi.fieldRadius),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.school_outlined,
                        size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Institute: ${MnitEligibility.mnitSchoolName}',
                        style: AppTextStyles.input(
                          color: AppColors.textPrimary,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_degreesData.isEmpty)
            AuthLabeledField(
              label: 'Degree',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius:
                      BorderRadius.circular(AuthFigmaUi.fieldRadius),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Loading degrees…',
                        style: AppTextStyles.inputHint(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ],
                ),
              ),
            )
          else
            _dropdown(
              label: 'Degree',
              value: _degree,
              items: _degreesData.keys.toList(),
              onChanged: (v) {
                setState(() {
                  _degree = v;
                  _branch = null;
                  _branches = v == null
                      ? []
                      : _degreesData[v]
                              ?.map((e) => e.toString())
                              .toList() ??
                          [];
                });
              },
            ),
          _dropdown(
            label: 'Specialization',
            value: _branch,
            items: _branches,
            onChanged: (v) => setState(() => _branch = v),
          ),
          _yearDropdown(
            label: 'Batch start',
            value: _batchStart,
            onChanged: (v) => setState(() => _batchStart = v),
          ),
          _yearDropdown(
            label: 'Batch end',
            value: _batchEnd,
            onChanged: (v) => setState(() => _batchEnd = v),
          ),
          const SizedBox(height: 20),
          AuthPrimaryButton(
            label: 'Next',
            icon: Icons.arrow_forward_rounded,
            onPressed: _saveAndNext,
          ),
        ],
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return AuthLabeledField(
      label: label,
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: items.contains(value) ? value : null,
        hint: Text(
          'Select',
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.inputHint(color: AppColors.textSecondary),
        ),
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.textSecondary,
        ),
        decoration: _fieldDecoration(),
        selectedItemBuilder: (context) => items
            .map(
              (e) => Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  e,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.input(color: AppColors.textPrimary),
                ),
              ),
            )
            .toList(),
        items: items
            .map(
              (e) => DropdownMenuItem(
                value: e,
                child: Text(
                  e,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.input(),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _yearDropdown({
    required String label,
    required int? value,
    required ValueChanged<int?> onChanged,
  }) {
    return AuthLabeledField(
      label: label,
      child: DropdownButtonFormField<int>(
        isExpanded: true,
        initialValue: value,
        hint: Text(
          'Year',
          style: AppTextStyles.inputHint(color: AppColors.textSecondary),
        ),
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.textSecondary,
        ),
        decoration: _fieldDecoration(),
        items: _years
            .map(
              (y) => DropdownMenuItem(
                value: y,
                child: Text('$y', style: AppTextStyles.input()),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  InputDecoration _fieldDecoration() => InputDecoration(
        filled: true,
        fillColor: AppColors.surfaceMuted,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuthFigmaUi.fieldRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuthFigmaUi.fieldRadius),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      );
}
