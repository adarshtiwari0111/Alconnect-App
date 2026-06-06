import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/controllers/splash_controller.dart';
import 'package:alconnect/core/constants/college_domains.dart';
import 'package:alconnect/core/utils/mnit_eligibility.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/features/auth/domain/onboarding_roles.dart';
import 'package:alconnect/features/auth/presentation/controllers/auth_signup_controller.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupEmailScreen extends StatefulWidget {
  const SignupEmailScreen({super.key});

  @override
  State<SignupEmailScreen> createState() => _SignupEmailScreenState();
}

class _SignupEmailScreenState extends State<SignupEmailScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  String? _emailError;

  late final AuthSignupController _draft;

  String get _role => MnitEligibility.normalizeRole(_draft.roleName.value);

  bool get _requiresMnitEmail => MnitEligibility.requiresMnitEmail(_role);

  bool get _isAlumni => MnitEligibility.isAlumniRole(_role);

  bool get _isRecruiter => _role == 'RECRUITER';

  @override
  void initState() {
    super.initState();
    _draft = Get.find<AuthSignupController>();
    _email.text = _draft.email.value;
    _password.text = _draft.password.value;
  }

  String? _validateEmail(String email) {
    if (email.isEmpty || !email.contains('@')) {
      return 'Enter a valid email address';
    }

    if (_requiresMnitEmail) {
      if (!CollegeDomains.isMnitEmail(email)) {
        return 'Use your MNIT email (name@mnit.ac.in).\n'
            'Personal and other college emails are not accepted for ${OnboardingRoles.displayLabel(_role)}.';
      }
    }

    if (_isRecruiter) {
      if (CollegeDomains.isPersonalEmail(email)) {
        return 'Use your company email address.\n'
            'Personal emails (Gmail, Yahoo etc.) are not accepted for recruiters.';
      }
    }

    return null;
  }

  String _emailHint() {
    if (_requiresMnitEmail) return 'name@mnit.ac.in';
    if (_isRecruiter) return 'name@company.com';
    return 'Enter your email';
  }

  String _emailLabel() {
    if (_requiresMnitEmail) return 'MNIT email';
    if (_isRecruiter) return 'Company email';
    return 'Email';
  }

  String _screenSubtitle() {
    if (_requiresMnitEmail) {
      return 'Use your @mnit.ac.in email to verify your account instantly.';
    }
    if (_isAlumni) {
      return 'Have an @mnit.ac.in email? Use it for instant verification.\n'
          'Otherwise, use any email — you\'ll upload a document next.';
    }
    if (_isRecruiter) {
      return 'Use your company email. You\'ll upload a document to verify your company.';
    }
    return 'Enter your email to continue.';
  }

  Future<void> _sendOtp() async {
    final email = _email.text.trim();
    final password = _password.text;

    final emailErr = _validateEmail(email);
    if (emailErr != null) {
      setState(() => _emailError = emailErr);
      return;
    }
    setState(() => _emailError = null);

    if (password.length < 6) {
      Get.snackbar('Password', 'Password must be at least 6 characters',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (_isAlumni) {
      _draft.isAlumniPersonalPath.value = !CollegeDomains.isMnitEmail(email);
    } else {
      _draft.isAlumniPersonalPath.value = false;
    }

    if (CollegeDomains.isMnitEmail(email)) {
      _draft.collegeEmail.value = email;
    } else {
      _draft.collegeEmail.value = '';
    }

    _draft.email.value = email;
    _draft.password.value = password;

    final splash = Get.find<SplashController>();
    splash.isLoading.value = true;
    try {
      final debugOtp = await Get.find<IEmailVerificationService>().sendOtp(
        email,
        role: _role,
      );
      _draft.emailVerified.value = false;
      _startResendTimer();
      if (debugOtp != null && debugOtp.isNotEmpty) {
        Get.snackbar('Dev OTP', debugOtp, snackPosition: SnackPosition.BOTTOM);
      }
      Get.toNamed(AppRoutes.signupOtp);
    } catch (e) {
      Get.snackbar('Email', e.toString().replaceFirst('Exception: ', ''),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      splash.isLoading.value = false;
    }
  }

  void _startResendTimer() {
    _draft.canResendEmailOtp.value = false;
    _draft.resendSeconds.value = 30;
    Future.doWhile(() async {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (!Get.isRegistered<AuthSignupController>()) return false;
      final next = _draft.resendSeconds.value - 1;
      if (next <= 0) {
        _draft.resendSeconds.value = 0;
        _draft.canResendEmailOtp.value = true;
        return false;
      }
      _draft.resendSeconds.value = next;
      return true;
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final splash = Get.find<SplashController>();

    return Stack(
      children: [
        AuthFigmaCardScaffold(
          onBack: () => Get.back(),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthPageTitle(
                title: _emailLabel(),
                subtitle: _screenSubtitle(),
              ),
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                   const Icon(Icons.verified_user_outlined,
                        size: 14, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      'Signing up as ${OnboardingRoles.displayLabel(_role)}',
                      style: AppTextStyles.helper(color: AppColors.primary)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              AuthIconField(
                label: _emailLabel(),
                controller: _email,
                hintText: _emailHint(),
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                errorText: _emailError,
                onChanged: (_) {
                  if (_emailError != null) {
                    setState(() => _emailError = null);
                  }
                },
              ),
              if (_isAlumni)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline,
                          size: 13, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'No @mnit.ac.in email? You can use Gmail — '
                          'we\'ll ask for a document to verify.',
                          style: AppTextStyles.helper(
                              color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
              AuthIconField(
                label: 'Password',
                controller: _password,
                hintText: 'Create a password',
                icon: Icons.lock_outline,
                obscureText: _obscure,
                suffix: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              const SizedBox(height: 20),
              AuthPrimaryButton(
                label: 'Send OTP',
                icon: Icons.send_rounded,
                onPressed: _sendOtp,
              ),
            ],
          ),
        ),
        Obx(() => AuthLoadingOverlay(visible: splash.isLoading.value)),
      ],
    );
  }
}
