import 'package:flutter/services.dart';
import 'package:get/get.dart';

/// UI bootstrap controller used by auth/splash flows.
///
/// Keeps small reactive state used by onboarding and auth forms.
class SplashController extends GetxController {
  late final Uint8List memoryImage;
  final RxBool isLoading = false.obs;
  final RxString password = "".obs;
  final RxBool isMatched = false.obs;
  final RxBool isObscure = true.obs;
  void updateMemoryImage() async {
    ByteData data = await rootBundle.load('assets/images/back_1.jpg');
    memoryImage = data.buffer.asUint8List();
  }
}
