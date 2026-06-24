import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/services/app_update_service.dart';
import 'package:alconnect/controllers/splash_controller.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Initial app gate that resolves auth state and redirects to the proper route.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final SplashController controller;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    controller = Get.find<SplashController>();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    );
    _fadeController.forward();

    _initializeApp();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
  await Future<void>.delayed(const Duration(milliseconds: 3000));
  // 'mounted' is provided by Flutter's State class and is true
  // while this State object is attached to the widget tree.
  // Because this method is async and contains awaits, it may resume
  // after the widget has been removed (dispose called). Checking
  // `mounted` prevents using `context`, calling `setState`, or
  // navigating when the State has already been disposed.
  if (!mounted) return;

    final updateService = AppUpdateService(apiService: Get.find<ApiService>());
    final updateRequirement = await updateService.checkForRequiredUpdate();
    if (!mounted) return;

    if (updateRequirement != null &&
        updateRequirement.updateRequired &&
        updateRequirement.forceUpdate) {
      await _showForceUpdateDialog(updateRequirement, updateService);
      return;
    }

    final tokenService = Get.find<ITokenService>();
    final hasToken = await tokenService.isLoggedIn();

    if (!hasToken) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    Get.offAllNamed(AppRoutes.navigation);
  }

  Future<void> _showForceUpdateDialog(
    AppUpdateRequirement requirement,
    AppUpdateService updateService,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Update required'),
          content: const Text(
            'A newer version of Origin is required to continue. '
            'Please update from the store.',
          ),
          actions: [
            FilledButton(
              onPressed: () => updateService.openStore(requirement.storeUrl),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AuthFullScreenBackground(),
          FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AuthLogoMark(size: 150),
                const SizedBox(height: 8),
                Text(
                  'Built for MNIT',
                  style: AppTextStyles.style(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.chipPurpleText,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 32,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                'A Flashbuilds Product',
                textAlign: TextAlign.center,
                style: AppTextStyles.style(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColors.white.withValues(alpha: 0.72),
                  letterSpacing: 0.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
