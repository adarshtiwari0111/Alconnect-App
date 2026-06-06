import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/core/constants/app_constants.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/controllers/splash_controller.dart';
import 'package:alconnect/features/auth/data/services/auth_services.dart';
import 'package:alconnect/features/auth/presentation/controllers/auth_signup_controller.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Login screen — Figma card-over-campus layout.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  String _firebaseLoginMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return 'Wrong email or password. Use the same password you set during signup, or tap Forgot password.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a few minutes and try again.';
      default:
        return e.message ?? 'Could not sign in. Check your email and password.';
    }
  }

  Future<void> _loginWithEmailPassword() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar(
        'Missing fields',
        'Please enter email and password',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final splash = Get.find<SplashController>();
    splash.isLoading.value = true;

    try {
      final userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        throw Exception('Login failed');
      }

      final authData = await Get.find<AuthServices>().firebaseLoginSignUp();
      final userJson = authData['user'];
      if (userJson is! Map) {
        throw Exception('Invalid authentication response');
      }
      final user = UserApp.fromJson(Map<String, dynamic>.from(userJson));

      await Get.find<NavigationController>().applyUserFromLogin(user);

      Get.offAllNamed(AppRoutes.navigation);
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Login Failed',
        _firebaseLoginMessage(e),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
        maxWidth: 400,
      );
    } finally {
      splash.isLoading.value = false;
    }
  }

  void _openForgotPassword() {
    Get.toNamed(
      AppRoutes.forgotPassword,
      arguments: _emailController.text.trim(),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final splash = Get.find<SplashController>();

    return Stack(
      children: [
        AuthFigmaCardScaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthPageTitle(
                centered: true,
                title: 'Welcome to ${AppConstants.appName}',
                subtitle: 'Student. Alumni. Opportunities',
              ),
              AuthIconField(
                label: 'Email',
                controller: _emailController,
                hintText: 'Please use your college email id',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
              ),
              AuthIconField(
                label: 'Password',
                controller: _passwordController,
                hintText: 'Enter correct password',
                icon: Icons.lock_outline,
                obscureText: _obscurePassword,
                suffix: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              AuthInlineLink(
                label: 'Forgot password?',
                onTap: _openForgotPassword,
              ),
              const SizedBox(height: 16),
              AuthPrimaryButton(
                label: 'Login',
                onPressed: _loginWithEmailPassword,
              ),
              AuthTextLink(
                prompt: 'New to ${AppConstants.appName}? ',
                actionLabel: 'Create an account',
                onTap: () {
                  Get.find<AuthSignupController>().resetDraft();
                  Get.toNamed(AppRoutes.signupAccount);
                },
              ),
            ],
          ),
        ),
        Obx(() => AuthLoadingOverlay(visible: splash.isLoading.value)),
      ],
    );
  }
}
