import 'package:get/get.dart';

/// Draft signup/onboarding state shared across the Figma auth wizard.
class AuthSignupController extends GetxController {
  final firstName = ''.obs;
  final lastName = ''.obs;
  final roleId = Rxn<int>();
  final roleName = ''.obs;

  final email = ''.obs;
  final password = ''.obs;
  final emailVerified = false.obs;
  final emailOtp = ''.obs;

  final degree = Rxn<String>();
  final specialization = Rxn<String>();
  final batchStart = Rxn<int>();
  final batchEnd = Rxn<int>();

  final company = ''.obs;
  final jobTitle = ''.obs;

  final mobile = ''.obs;
  final phoneOtp = ''.obs;
  final phoneOtpSent = false.obs;
  final mobileVerified = false.obs;

  final profileImagePath = Rxn<String>();

  // Verification
  final verificationStatus = 'unverified'.obs;
  // 'unverified' | 'verified' | 'pending_document' | 'pending_review' | 'rejected'

  final collegeEmail = ''.obs;
  final isAlumniPersonalPath = false.obs;
  final documentUrl = ''.obs;
  final documentType = ''.obs;

  final resendSeconds = 30.obs;
  final canResendEmailOtp = false.obs;

  String get fullName {
    final parts = [firstName.value.trim(), lastName.value.trim()]
        .where((p) => p.isNotEmpty);
    return parts.join(' ');
  }

  void resetDraft() {
    firstName.value = '';
    lastName.value = '';
    roleId.value = null;
    roleName.value = '';
    email.value = '';
    password.value = '';
    emailVerified.value = false;
    emailOtp.value = '';
    degree.value = null;
    specialization.value = null;
    batchStart.value = null;
    batchEnd.value = null;
    company.value = '';
    jobTitle.value = '';
    mobile.value = '';
    phoneOtp.value = '';
    phoneOtpSent.value = false;
    mobileVerified.value = false;
    profileImagePath.value = null;
    verificationStatus.value = 'unverified';
    collegeEmail.value = '';
    isAlumniPersonalPath.value = false;
    documentUrl.value = '';
    documentType.value = '';
    resendSeconds.value = 30;
    canResendEmailOtp.value = false;
  }
}
