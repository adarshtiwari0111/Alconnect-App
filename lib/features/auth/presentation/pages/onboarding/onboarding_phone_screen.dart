import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/controllers/splash_controller.dart';
import 'package:alconnect/features/auth/data/services/auth_services.dart';
import 'package:alconnect/features/auth/presentation/controllers/auth_signup_controller.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingPhoneScreen extends StatefulWidget {
  const OnboardingPhoneScreen({super.key});

  @override
  State<OnboardingPhoneScreen> createState() => _OnboardingPhoneScreenState();
}

class _OnboardingPhoneScreenState extends State<OnboardingPhoneScreen> {
  final _mobile = TextEditingController();
  String _otp = '';
  bool _otpSent = false;
  bool _loading = false;

  late final AuthSignupController _draft;

  @override
  void initState() {
    super.initState();
    _draft = Get.find<AuthSignupController>();
    if (_draft.mobile.value.isNotEmpty) {
      _mobile.text = _draft.mobile.value;
    }
    _otpSent = _draft.phoneOtpSent.value;
  }

  @override
  void dispose() {
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final mobile = _mobile.text.trim();
    if (mobile.length < 10) {
      _snack('Enter a valid mobile number');
      return;
    }

    setState(() => _loading = true);
    try {
      final response =
          await Get.find<AuthServices>().sendPhoneOtp(mobile: mobile);
      if (response.statusCode == 200) {
        _draft.mobile.value = mobile;
        _draft.phoneOtpSent.value = true;
        setState(() => _otpSent = true);
        final debugOtp = response.data?['data']?['debugOtp'];
        if (debugOtp != null) {
          _snack('Dev OTP: $debugOtp');
        } else {
          _snack('Verification code sent');
        }
      } else {
        _snack('Could not send code');
      }
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verify() async {
    final mobile = _mobile.text.trim();
    if (_otp.length != 6) {
      _snack('Enter the 6-digit code');
      return;
    }

    setState(() => _loading = true);
    try {
      final response = await Get.find<AuthServices>().verifyPhoneOtp(
        mobile: mobile,
        otp: _otp,
      );
      if (response.statusCode == 200) {
        _draft.mobileVerified.value = true;
        Get.offNamed(AppRoutes.onboardingPhoto);
      } else {
        _snack('Verification failed');
      }
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String message) {
    Get.snackbar('Phone', message, snackPosition: SnackPosition.BOTTOM);
  }

  void _continueToPhoto() {
    Get.offNamed(AppRoutes.onboardingPhoto);
  }

  @override
  Widget build(BuildContext context) {
    final splash = Get.find<SplashController>();

    return Stack(
      children: [
        AuthFigmaCardScaffold(
          onBack: () => Get.back(),
          showSkip: true,
          onSkip: _continueToPhoto,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthPageTitle(
                title: 'Phone verification',
                subtitle: 'Verify your mobile number with OTP',
              ),
              AuthIconField(
                label: 'Mobile number',
                controller: _mobile,
                hintText: '10-digit mobile number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                readOnly: _otpSent,
                suffix: _otpSent
                    ? IconButton(
                        icon: const Icon(Icons.edit, size: 20),
                        onPressed: () => setState(() {
                          _otpSent = false;
                          _draft.phoneOtpSent.value = false;
                        }),
                      )
                    : null,
              ),
              if (!_otpSent) ...[
                const SizedBox(height: 12),
                AuthOutlineButton(
                  label: 'Send OTP',
                  onPressed: _loading ? null : _sendOtp,
                ),
              ] else ...[
                const SizedBox(height: 8),
                AuthOtpInput(
                  length: 6,
                  onChanged: (v) => _otp = v,
                  onCompleted: (_) => _verify(),
                ),
                const SizedBox(height: 20),
                AuthPrimaryButton(
                  label: 'Verify',
                  icon: Icons.verified_outlined,
                  onPressed: _loading ? null : _verify,
                ),
              ],
            ],
          ),
        ),
        Obx(() => AuthLoadingOverlay(visible: splash.isLoading.value)),
      ],
    );
  }
}
