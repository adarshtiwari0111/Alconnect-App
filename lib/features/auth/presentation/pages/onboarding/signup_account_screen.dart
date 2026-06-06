import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/features/auth/domain/onboarding_roles.dart';
import 'package:alconnect/features/auth/presentation/controllers/auth_signup_controller.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupAccountScreen extends StatefulWidget {
  const SignupAccountScreen({super.key});

  @override
  State<SignupAccountScreen> createState() => _SignupAccountScreenState();
}

class _SignupAccountScreenState extends State<SignupAccountScreen> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  List<Map<String, dynamic>> _roles = [];
  int? _selectedRoleId;
  // bool _loadingRoles = false;

  late final AuthSignupController _draft;

  @override
  void initState() {
    super.initState();
    _draft = Get.find<AuthSignupController>();
    _firstName.text = _draft.firstName.value;
    _lastName.text = _draft.lastName.value;
    _selectedRoleId = _draft.roleId.value;
    // _loadRoles();
    
    _roles = [{'id': 1, 'name': 'STUDENT'}, {'id': 2, 'name': 'ALUMNI'}, {'id': 8, 'name': 'FACULTY'}, {'id': 9, 'name': 'ADMINISTRATIVE'}, {'id': 10, 'name': 'RECRUITER'}];
  }

  // Future<void> _loadRoles() async {
  //   try {
  //     final roles = await Get.find<IOnboardingService>().fetchRoles();
  //     if (!mounted) return;
  //     setState(() {
  //       _roles = roles;
  //       _loadingRoles = false;
  //     });
  //   } catch (e) {
  //     if (!mounted) return;
  //     setState(() => _loadingRoles = false);
  //     Get.snackbar('Roles', e.toString(), snackPosition: SnackPosition.BOTTOM);
  //   }
  // }

  void _next() {
    if (_firstName.text.trim().isEmpty || _lastName.text.trim().isEmpty) {
      Get.snackbar('Create account', 'Enter your first and last name',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_selectedRoleId == null) {
      Get.snackbar('Create account', 'Select your role',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    Map<String, dynamic>? role;
    for (final r in _roles) {
      final id = r['id'];
      final roleId = id is int ? id : int.tryParse('$id');
      if (roleId == _selectedRoleId) {
        role = r;
        break;
      }
    }

    _draft.firstName.value = _firstName.text.trim();
    _draft.lastName.value = _lastName.text.trim();
    _draft.roleId.value = _selectedRoleId;
    _draft.roleName.value = role?['name']?.toString() ?? '';

    Get.toNamed(AppRoutes.signupEmail);
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthFigmaCardScaffold(
      onBack: () => Get.back(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthPageTitle(
            title: 'Create account',
            subtitle: 'Tell us who you are on campus',
          ),
          AuthIconField(
            label: 'First name',
            controller: _firstName,
            hintText: 'First name',
            icon: Icons.person_outline,
          ),
          AuthIconField(
            label: 'Last name',
            controller: _lastName,
            hintText: 'Last name',
            icon: Icons.person_outline,
          ),
          AuthLabeledField(
            label: 'Role',
            child: 
            // _loadingRoles
            //     ? const Padding(
            //         padding: EdgeInsets.symmetric(vertical: 16),
            //         child: Center(child: CircularProgressIndicator()),
            //       )
            //     :
                 DropdownButtonFormField<int>(
                    initialValue: _selectedRoleId,
                    hint: Text(
                      'Select role',
                      style: AppTextStyles.inputHint(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.surfaceMuted,
                      prefixIcon: Icon(
                        Icons.school_outlined,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AuthFigmaUi.fieldRadius,
                        ),
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AuthFigmaUi.fieldRadius,
                        ),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                    items: _roles
                        .map(
                          (r) {
                            final id = r['id'];
                            final roleId =
                                id is int ? id : int.tryParse('$id');
                            return DropdownMenuItem<int>(
                              value: roleId,
                              child: Text(
                                OnboardingRoles.displayLabel(
                                  r['name']?.toString() ?? '',
                                ),
                                style: AppTextStyles.input(),
                              ),
                            );
                          },
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _selectedRoleId = v),
                  ),
          ),
          const SizedBox(height: 20),
          AuthPrimaryButton(
            label: 'Next',
            icon: Icons.arrow_forward_rounded,
            onPressed: _next,
          ),
          AuthTextLink(
            prompt: 'Already have an account? ',
            actionLabel: 'Sign in',
            onTap: () => Get.offNamed(AppRoutes.login),
          ),
        ],
      ),
    );
  }
}
