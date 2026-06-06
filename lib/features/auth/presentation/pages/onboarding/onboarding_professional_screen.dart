import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/controllers/splash_controller.dart';
import 'package:alconnect/core/utils/mnit_eligibility.dart';
import 'package:alconnect/features/auth/data/services/auth_services.dart';
import 'package:alconnect/features/auth/presentation/controllers/auth_signup_controller.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:alconnect/models/user/profile_entry_models.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OnboardingProfessionalScreen extends StatefulWidget {
  const OnboardingProfessionalScreen({super.key});

  @override
  State<OnboardingProfessionalScreen> createState() =>
      _OnboardingProfessionalScreenState();
}

class _OnboardingProfessionalScreenState
    extends State<OnboardingProfessionalScreen> {
  final _company = TextEditingController();
  final _jobTitle = TextEditingController();
  late final AuthSignupController _draft;

  @override
  void initState() {
    super.initState();
    _draft = Get.find<AuthSignupController>();
    _company.text = _draft.company.value;
    _jobTitle.text = _draft.jobTitle.value;
  }

  @override
  void dispose() {
    _company.dispose();
    _jobTitle.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (!_draft.emailVerified.value) {
      Get.snackbar('Email', 'Verify your email first',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final role = MnitEligibility.normalizeRole(_draft.roleName.value);
    if (MnitEligibility.requiresMnitEducation(role)) {
      final batchLabel = _batchLabel();
      final error = MnitEligibility.validateMnitEducationForRole(
        role,
        school: MnitEligibility.mnitSchoolName,
        endYear: batchLabel,
        batchEnd: _draft.batchEnd.value,
        degree: _draft.degree.value,
        fieldOfStudy: _draft.specialization.value,
      );
      if (error != null) {
        Get.snackbar('Education', error, snackPosition: SnackPosition.BOTTOM);
        return;
      }
    }

    _draft.company.value = _company.text.trim();
    _draft.jobTitle.value = _jobTitle.text.trim();

    final splash = Get.find<SplashController>();
    splash.isLoading.value = true;

    final email = _draft.email.value;
    final password = _draft.password.value;
    final name = _draft.fullName;

    try {
      final userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        throw Exception('User creation failed');
      }

      await userCredential.user!.updateDisplayName(name);

      await Get.find<AuthServices>().firebaseLoginSignUp();

      final batchLabel = _batchLabel();
      final educations = <ProfileEducation>[];
      if (MnitEligibility.requiresMnitEducation(role) ||
          (_draft.degree.value != null &&
              _draft.specialization.value != null)) {
        educations.add(
          ProfileEducation(
            school: MnitEligibility.mnitSchoolName,
            degree: _draft.degree.value!,
            fieldOfStudy: _draft.specialization.value!,
            startYear: _draft.batchStart.value?.toString() ?? '',
            endYear: batchLabel ?? '',
          ),
        );
      }

      await Get.find<AuthServices>().updateProfile(
        name: name,
        role: _draft.roleName.value,
        degree: _draft.degree.value,
        department: _draft.specialization.value,
        batch: batchLabel,
        company: _draft.company.value.isNotEmpty ? _draft.company.value : null,
        designation:
            _draft.jobTitle.value.isNotEmpty ? _draft.jobTitle.value : null,
        educations: educations.isEmpty ? null : educations,
        verificationDocumentUrl: _draft.documentUrl.value.isNotEmpty
            ? _draft.documentUrl.value
            : null,
        verificationDocumentType: _draft.documentType.value.isNotEmpty
            ? _draft.documentType.value
            : null,
        collegeEmail: _draft.collegeEmail.value.isNotEmpty
            ? _draft.collegeEmail.value
            : null,
      );

      Get.offNamed(AppRoutes.onboardingPhone);
    } on FirebaseAuthException catch (e) {
      Get.snackbar(
        'Sign up failed',
        e.message ?? 'Could not create account',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      splash.isLoading.value = false;
    }
  }

  String? _batchLabel() {
    final start = _draft.batchStart.value;
    final end = _draft.batchEnd.value;
    if (start != null && end != null) return '$start–$end';
    if (end != null) return end.toString();
    if (start != null) return start.toString();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final splash = Get.find<SplashController>();

    return Stack(
      children: [
        AuthFigmaCardScaffold(
          onBack: () => Get.back(),
          showSkip: true,
          onSkip: _createAccount,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthPageTitle(
                title: 'Professional identity',
                subtitle: 'Where you work or what you do (optional)',
              ),
              AuthIconField(
                label: 'Company',
                controller: _company,
                hintText: 'Company or organization',
                icon: Icons.business_outlined,
              ),
              AuthIconField(
                label: 'Job title',
                controller: _jobTitle,
                hintText: 'Your role',
                icon: Icons.work_outline,
              ),
              const SizedBox(height: 20),
              AuthPrimaryButton(
                label: 'Create account',
                icon: Icons.check_rounded,
                onPressed: _createAccount,
              ),
            ],
          ),
        ),
        Obx(() => AuthLoadingOverlay(visible: splash.isLoading.value)),
      ],
    );
  }
}
