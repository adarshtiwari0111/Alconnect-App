import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/features/auth/data/services/auth_services.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/features/profile/presentation/widgets/profile_ui.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// Prompts the user to verify their mobile number via SMS OTP.
class MobileVerificationCard extends StatefulWidget {
  const MobileVerificationCard({
    super.key,
    required this.theme,
    required this.user,
    this.onVerified,
  });

  final ProfileTheme theme;
  final UserApp user;
  final VoidCallback? onVerified;

  @override
  State<MobileVerificationCard> createState() => _MobileVerificationCardState();
}

class _MobileVerificationCardState extends State<MobileVerificationCard> {
  final _mobileController = TextEditingController();
  final _otpController = TextEditingController();
  bool _otpSent = false;
  bool _loading = false;

  ProfileTheme get theme => widget.theme;

  @override
  void initState() {
    super.initState();
    if (widget.user.mobile.isNotEmpty) {
      _mobileController.text = widget.user.mobile;
    }
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final mobile = _mobileController.text.trim();
    if (mobile.length < 10) {
      _showMessage('Enter a valid mobile number');
      return;
    }

    setState(() => _loading = true);
    try {
      final auth = Get.find<AuthServices>();
      final response = await auth.sendPhoneOtp(mobile: mobile);
      if (response.statusCode == 200) {
        setState(() => _otpSent = true);
        final debugOtp = response.data?['data']?['debugOtp'];
        if (debugOtp != null) {
          _showMessage('Dev OTP: $debugOtp');
        } else {
          _showMessage('Verification code sent');
        }
      } else {
        _showMessage('Could not send code');
      }
    } catch (e) {
      _showMessage(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    final mobile = _mobileController.text.trim();
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      _showMessage('Enter the 6-digit code');
      return;
    }

    setState(() => _loading = true);
    try {
      final auth = Get.find<AuthServices>();
      final response = await auth.verifyPhoneOtp(mobile: mobile, otp: otp);
      if (response.statusCode == 200 && response.data?['data'] != null) {
        final updated = UserApp.fromJson(
          Map<String, dynamic>.from(response.data!['data'] as Map),
        );
        if (Get.isRegistered<NavigationController>()) {
          await Get.find<NavigationController>().applyUserPatch(updated);
        }
        widget.onVerified?.call();
        _showMessage('Mobile number verified');
      } else {
        _showMessage('Verification failed');
      }
    } catch (e) {
      _showMessage(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppTextStyles.helper(color: theme.textSecondary),
      filled: true,
      fillColor: theme.surfaceMuted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: theme.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user.mobileVerified) {
      final verifiedAt = widget.user.mobileVerifiedAt;
      final verifiedLabel = verifiedAt != null
          ? 'Verified on ${verifiedAt.toLocal().toString().split('.').first}'
          : null;

      return ProfileSurfaceCard(
        theme: theme,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.verified_rounded, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mobile verified',
                    style: AppTextStyles.bodyBold(color: theme.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.user.mobile,
                    style: AppTextStyles.body(color: theme.textPrimary),
                  ),
                  if (verifiedLabel != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      verifiedLabel,
                      style: AppTextStyles.helper(color: theme.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ProfileSurfaceCard(
      theme: theme,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Verify mobile number',
            style: AppTextStyles.titleSmall(color: theme.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            widget.user.emailVerified
                ? 'Required to post jobs and internships.'
                : 'Verify your email and mobile to post jobs.',
            style: AppTextStyles.helper(color: theme.textSecondary),
          ),
          if (!widget.user.emailVerified) ...[
            const SizedBox(height: 8),
            Text(
              'Email not verified yet — sign in with a verified account.',
              style: AppTextStyles.helper(color: AppColors.error),
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _mobileController,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: _fieldDecoration('Mobile number'),
          ),
          if (_otpSent) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _fieldDecoration('6-digit code').copyWith(
                counterText: '',
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (_loading)
            const Center(
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (!_otpSent)
            FilledButton(
              onPressed: widget.user.emailVerified ? _sendOtp : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Send code'),
            )
          else
            FilledButton(
              onPressed: _verifyOtp,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Verify'),
            ),
        ],
      ),
    );
  }
}
