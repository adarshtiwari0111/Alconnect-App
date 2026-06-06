import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/controllers/splash_controller.dart';
import 'package:alconnect/core/services/global_upload_service.dart';
import 'package:alconnect/features/auth/data/services/auth_services.dart';
import 'package:alconnect/features/auth/presentation/controllers/auth_signup_controller.dart';
import 'package:alconnect/features/auth/presentation/pages/profile_creation/widgets/profile_avatar_picker.dart';
import 'package:alconnect/features/auth/presentation/utils/profile_image_crop.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_figma_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

class OnboardingPhotoScreen extends StatefulWidget {
  const OnboardingPhotoScreen({super.key});

  @override
  State<OnboardingPhotoScreen> createState() => _OnboardingPhotoScreenState();
}

class _OnboardingPhotoScreenState extends State<OnboardingPhotoScreen> {
  final _picker = ImagePicker();
  final _uploadService = GlobalUploadService();
  CroppedFile? _pickedImage;
  late final AuthSignupController _draft;

  @override
  void initState() {
    super.initState();
    _draft = Get.find<AuthSignupController>();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;

    final cropped = await ProfileImageCrop.crop(picked.path);

    if (cropped != null) {
      setState(() {
        _pickedImage = cropped;
        _draft.profileImagePath.value = cropped.path;
      });
    }
  }

  Future<void> _finish() async {
    final splash = Get.find<SplashController>();
    splash.isLoading.value = true;

    try {
      String? photoUrl;
      if (_pickedImage != null) {
        photoUrl = await _uploadService.uploadImage(_pickedImage!.path);
      }

      final firebaseUser = FirebaseAuth.instance.currentUser;
      final name = _draft.fullName.isNotEmpty
          ? _draft.fullName
          : (firebaseUser?.displayName ?? 'User');

      await Get.find<AuthServices>().updateProfile(
        name: name,
        photoURL: photoUrl ?? firebaseUser?.photoURL ?? 'Nill',
        mobile: _draft.mobile.value.isNotEmpty ? _draft.mobile.value : null,
        role: _draft.roleName.value.isNotEmpty ? _draft.roleName.value : null,
      );

      _draft.resetDraft();
      Get.offAllNamed(AppRoutes.navigation);
    } catch (e) {
      Get.snackbar(
        'Profile',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      splash.isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final splash = Get.find<SplashController>();
    final firebasePhoto = FirebaseAuth.instance.currentUser?.photoURL;

    return Stack(
      children: [
        AuthFigmaCardScaffold(
          onBack: () => Get.back(),
          showSkip: true,
          onSkip: _finish,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthPageTitle(
                title: 'Profile picture',
                subtitle: 'Add a photo so people recognize you',
              ),
              ProfileAvatarPicker(
                onTap: () => _showPickerSheet(),
                pickedImage: _pickedImage,
                photoUrl: firebasePhoto,
              ),
              const SizedBox(height: 16),
              AuthOutlineButton(
                label: 'Upload photo',
                icon: Icons.photo_library_outlined,
                onPressed: () => _pickImage(ImageSource.gallery),
              ),
              const SizedBox(height: 12),
              AuthOutlineButton(
                label: 'Take photo',
                icon: Icons.camera_alt_outlined,
                onPressed: () => _pickImage(ImageSource.camera),
              ),
              const SizedBox(height: 20),
              AuthPrimaryButton(
                label: 'Finish',
                icon: Icons.check_rounded,
                onPressed: _finish,
              ),
            ],
          ),
        ),
        Obx(() => AuthLoadingOverlay(visible: splash.isLoading.value)),
      ],
    );
  }

  void _showPickerSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }
}
