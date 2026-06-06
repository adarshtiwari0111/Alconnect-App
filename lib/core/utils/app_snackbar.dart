import 'package:alconnect/app/theme/app_colors.dart';
import 'package:get/get.dart';

class AppSnackbar {
  static void error(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.errorBackground,
      colorText: AppColors.errorText,
    );
  }

  static void success(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.successBackground,
      colorText: AppColors.successText,
    );
  }

  static void info(String message) {
    Get.snackbar(
      'Info',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.infoBackground,
      colorText: AppColors.infoText,
    );
  }
}
