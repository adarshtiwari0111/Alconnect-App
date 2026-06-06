import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/controllers/splash_controller.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/utils/mnit_eligibility.dart';
import 'package:alconnect/features/auth/presentation/controllers/auth_signup_controller.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupOtpScreen extends StatefulWidget {
  const SignupOtpScreen({super.key});

  @override
  State<SignupOtpScreen> createState() => _SignupOtpScreenState();
}

class _SignupOtpScreenState extends State<SignupOtpScreen> {
  String _otp = '';
  late final AuthSignupController _draft;

  @override
  void initState() {
    super.initState();
    _draft = Get.find<AuthSignupController>();
  }

  Future<void> _verify() async {
    if (_otp.length != 6) {
      Get.snackbar('OTP', 'Enter the 6-digit code',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final splash = Get.find<SplashController>();
    splash.isLoading.value = true;
    try {
      final ok = await Get.find<IEmailVerificationService>().verifyOtp(
        _draft.email.value,
        _otp,
        role: MnitEligibility.normalizeRole(_draft.roleName.value),
      );
      if (!ok) {
        Get.snackbar('OTP', 'Verification failed',
            snackPosition: SnackPosition.BOTTOM);
        return;
      }
      _draft.emailVerified.value = true;
      _draft.emailOtp.value = _otp;

      final role = MnitEligibility.normalizeRole(_draft.roleName.value);
      final needsDocument =
          _draft.isAlumniPersonalPath.value || role == 'RECRUITER';

      if (needsDocument) {
        Get.toNamed(AppRoutes.verificationDocument);
      } else {
        _draft.verificationStatus.value = 'verified';
        Get.toNamed(AppRoutes.onboardingEducation);
      }
    } catch (e) {
      Get.snackbar('OTP', e.toString().replaceFirst('Exception: ', ''),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      splash.isLoading.value = false;
    }
  }

  Future<void> _resend() async {
    if (!_draft.canResendEmailOtp.value) return;
    final splash = Get.find<SplashController>();
    splash.isLoading.value = true;
    try {
      final debugOtp = await Get.find<IEmailVerificationService>().sendOtp(
        _draft.email.value,
        role: MnitEligibility.normalizeRole(_draft.roleName.value),
      );
      _draft.canResendEmailOtp.value = false;
      _draft.resendSeconds.value = 30;
      if (debugOtp != null && debugOtp.isNotEmpty) {
        Get.snackbar('Dev OTP', debugOtp, snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('OTP', e.toString().replaceFirst('Exception: ', ''),
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      splash.isLoading.value = false;
    }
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
                title: 'Verify email',
                subtitle: 'Enter the code sent to ${_draft.email.value}',
              ),
              const SizedBox(height: 8),
              AuthOtpInput(
                length: 6,
                onChanged: (v) => _otp = v,
                onCompleted: (_) => _verify(),
              ),
              Obx(
                () => AuthResendRow(
                  secondsRemaining: _draft.resendSeconds.value,
                  canResend: _draft.canResendEmailOtp.value,
                  onResend: _resend,
                ),
              ),
              const SizedBox(height: 24),
              AuthPrimaryButton(
                label: 'Verify',
                icon: Icons.check_rounded,
                onPressed: _verify,
              ),
            ],
          ),
        ),
        Obx(() => AuthLoadingOverlay(visible: splash.isLoading.value)),
      ],
    );
  }
}
