import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/features/auth/data/services/auth_services.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:alconnect/controllers/splash_controller.dart';

/// Two-step registration — Figma layout with global app colors.
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _pageController = PageController();
  int _step = 0;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  final _dobDisplayController = TextEditingController();
  DateTime? _dateOfBirth;
  String? _gender;

  static const _genders = [
    'Male',
    'Female',
    'Other',
    'Prefer not to say',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Get.offNamed(AppRoutes.signupAccount);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _dobDisplayController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    setState(() => _step = step);
    _pageController.animateToPage(
      step,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  bool _validateStep1() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (_nameController.text.trim().isEmpty) {
      _snack('Please enter your full name');
      return false;
    }
    if (email.isEmpty || !email.contains('@')) {
      _snack('Please enter a valid email');
      return false;
    }
    if (password.length < 6) {
      _snack('Password must be at least 6 characters');
      return false;
    }
    return true;
  }

  bool _validateStep2() {
    if (_usernameController.text.trim().isEmpty) {
      _snack('Please choose a username');
      return false;
    }
    if (_dateOfBirth == null) {
      _snack('Please select your date of birth');
      return false;
    }
    if (_gender == null || _gender!.isEmpty) {
      _snack('Please select your gender');
      return false;
    }
    return true;
  }

  void _snack(String message) {
    Get.snackbar(
      'Sign up',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: DateTime(1960),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dateOfBirth = picked;
        _dobDisplayController.text = _dobLabel;
      });
    }
  }

  Future<void> _createAccount() async {
    if (!_validateStep2()) return;

    final splash = Get.find<SplashController>();
    splash.isLoading.value = true;

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final batchYear = _dateOfBirth?.year.toString() ?? '';

    try {
      final userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        throw Exception('User creation failed');
      }

      await userCredential.user!.updateDisplayName(name);

      final authData = await Get.find<AuthServices>().firebaseLoginSignUp();
      final userJson = authData['user'];
      if (userJson is! Map) {
        throw Exception('Invalid authentication response');
      }
      var user = UserApp.fromJson(Map<String, dynamic>.from(userJson));
      user = user.copyWith(
        name: name.isNotEmpty ? name : user.name,
        email: email.isNotEmpty ? email : user.email,
        instituteId: username,
        batch: batchYear.isNotEmpty ? batchYear : user.batch,
        headline: _gender ?? user.headline,
      );

      if (user.profileCompleted == true) {
        await Get.find<NavigationController>().applyUserFromLogin(user);
        Get.offAllNamed(AppRoutes.navigation);
      } else {
        Get.offAllNamed(AppRoutes.profileCreation, arguments: user);
      }
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Sign Up Failed',
        e.message ?? 'Could not create account',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      splash.isLoading.value = false;
    }
  }

  String get _dobLabel {
    if (_dateOfBirth == null) return 'Select date of birth';
    final d = _dateOfBirth!;
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final splash = Get.find<SplashController>();

    return Stack(
      children: [
        AuthFigmaScaffold(
          showBack: true,
          onBack: () {
            if (_step > 0) {
              _goToStep(0);
            } else {
              Get.back();
            }
          },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const Center(child: AuthLogoMark(size: 48)),
              const SizedBox(height: 16),
              AuthPageTitle(
                title: _step == 0 ? 'Create an account' : 'About you',
                subtitle: _step == 0
                    ? 'Join your campus network'
                    : 'A few more details to get started',
              ),
              SizedBox(
                height: 320,
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildStep1(),
                    _buildStep2(),
                  ],
                ),
              ),
              AuthPrimaryButton(
                label: _step == 0 ? 'Next' : 'Create account',
                icon: _step == 0 ? Icons.arrow_forward_rounded : Icons.check_rounded,
                onPressed: () {
                  if (_step == 0) {
                    if (_validateStep1()) _goToStep(1);
                  } else {
                    _createAccount();
                  }
                },
              ),
              AuthTextLink(
                prompt: 'Already have an account? ',
                actionLabel: 'Sign in',
                onTap: () => Get.offNamed(AppRoutes.login),
              ),
            ],
          ),
        ),
        Obx(() => AuthLoadingOverlay(visible: splash.isLoading.value)),
      ],
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthLabeledField(
          label: 'Full name',
          child: AuthFigmaTextField(
            controller: _nameController,
            hintText: 'Enter your full name',
            keyboardType: TextInputType.name,
          ),
        ),
        AuthLabeledField(
          label: 'Email',
          child: AuthFigmaTextField(
            controller: _emailController,
            hintText: 'Enter your email',
            keyboardType: TextInputType.emailAddress,
          ),
        ),
        AuthLabeledField(
          label: 'Password',
          child: AuthFigmaTextField(
            controller: _passwordController,
            hintText: 'Create a password',
            obscureText: true,
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthLabeledField(
          label: 'Username',
          child: AuthFigmaTextField(
            controller: _usernameController,
            hintText: 'Choose a username',
          ),
        ),
        AuthLabeledField(
          label: 'Date of birth',
          child: AuthFigmaTextField(
            controller: _dobDisplayController,
            hintText: 'Select date of birth',
            readOnly: true,
            onTap: _pickDateOfBirth,
          ),
        ),
        AuthLabeledField(
          label: 'Gender',
          child: DropdownButtonFormField<String>(
            initialValue: _gender,
            hint: Text(
              'Select gender',
              style: AppTextStyles.inputHint(color: AppColors.textSecondary),
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surfaceMuted,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AuthFigmaUi.fieldRadius),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(AuthFigmaUi.fieldRadius),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
            items: _genders
                .map(
                  (g) => DropdownMenuItem(
                    value: g,
                    child: Text(g, style: AppTextStyles.input()),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _gender = v),
          ),
        ),
      ],
    );
  }
}
