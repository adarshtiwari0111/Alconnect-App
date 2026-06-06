import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/features/auth/data/services/auth_services.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Sends a Firebase password reset email and confirms next steps for the user.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _isSubmitting = false;
  bool _emailSent = false;
  String? _emailError;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is String && args.trim().isNotEmpty) {
      _emailController.text = args.trim();
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return 'Enter your email address';
    if (!trimmed.contains('@') || !trimmed.contains('.')) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String _resetErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Enter a valid email address';
      case 'too-many-requests':
        return 'Too many attempts. Wait a few minutes and try again.';
      default:
        return e.message ?? 'Could not send reset email. Try again.';
    }
  }

  Future<void> _sendResetEmail() async {
    final email = _emailController.text.trim();
    final validationError = _validateEmail(email);
    if (validationError != null) {
      setState(() => _emailError = validationError);
      return;
    }

    setState(() {
      _emailError = null;
      _isSubmitting = true;
    });

    try {
      await Get.find<AuthServices>().sendPasswordResetEmail(email);
      if (!mounted) return;
      setState(() => _emailSent = true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _emailError = _resetErrorMessage(e);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _emailError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthPageTitle(
          title: 'Forgot password?',
          subtitle:
              'Enter the email you used to sign up. We\'ll send a link to reset your password.',
        ),
        AuthIconField(
          label: 'Email',
          controller: _emailController,
          hintText: 'Enter your email address',
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          errorText: _emailError,
          onChanged: (_) {
            if (_emailError != null) {
              setState(() => _emailError = null);
            }
          },
        ),
        const SizedBox(height: 8),
        AuthPrimaryButton(
          label: 'Send reset link',
          onPressed: _isSubmitting ? null : _sendResetEmail,
        ),
        const SizedBox(height: 12),
        AuthTextLink(
          prompt: 'Remember your password? ',
          actionLabel: 'Back to login',
          onTap: () => Get.back(),
        ),
      ],
    );
  }

  Widget _buildSuccess() {
    final email = _emailController.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.successBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.mark_email_read_outlined,
            color: AppColors.successText,
            size: 28,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Check your inbox',
          style: AppTextStyles.displayTitle(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          'If an account exists for $email, we sent password reset instructions. '
          'Open the link in the email to choose a new password.',
          style: AppTextStyles.subtitle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 8),
        Text(
          'Didn\'t receive it? Check spam or try again in a few minutes.',
          style: AppTextStyles.body(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),
        AuthPrimaryButton(
          label: 'Resend email',
          onPressed: _isSubmitting ? null : _sendResetEmail,
        ),
        const SizedBox(height: 12),
        AuthTextLink(
          prompt: '',
          actionLabel: 'Back to login',
          onTap: () => Get.offNamed(AppRoutes.login),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AuthFigmaCardScaffold(
          onBack: () => Get.back(),
          body: _emailSent ? _buildSuccess() : _buildForm(),
        ),
        AuthLoadingOverlay(visible: _isSubmitting),
      ],
    );
  }
}
