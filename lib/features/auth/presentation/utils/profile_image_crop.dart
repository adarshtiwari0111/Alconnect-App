import 'package:alconnect/app/theme/app_colors.dart';
import 'package:image_cropper/image_cropper.dart';

/// Shared uCrop / TOCropViewController settings for profile photos.
abstract final class ProfileImageCrop {
  static Future<CroppedFile?> crop(String sourcePath) {
    return ImageCropper().cropImage(
      sourcePath: sourcePath,
      compressQuality: 85,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop photo',
          toolbarColor: AppColors.primary,
          toolbarWidgetColor: AppColors.white,
          activeControlsWidgetColor: AppColors.primary,
          statusBarLight: false,
          navBarLight: false,
          backgroundColor: AppColors.black87,
          cropFrameColor: AppColors.primary,
          cropGridColor: AppColors.white.withValues(alpha: 0.55),
          cropStyle: CropStyle.circle,
          lockAspectRatio: true,
          initAspectRatio: CropAspectRatioPreset.square,
          hideBottomControls: false,
        ),
        IOSUiSettings(
          title: 'Crop photo',
          doneButtonTitle: 'Done',
          cancelButtonTitle: 'Cancel',
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
        ),
      ],
    );
  }

  static Future<CroppedFile?> cropCover(String sourcePath) {
    return ImageCropper().cropImage(
      sourcePath: sourcePath,
      compressQuality: 85,
      aspectRatio: const CropAspectRatio(ratioX: 16, ratioY: 9),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop cover',
          toolbarColor: AppColors.primary,
          toolbarWidgetColor: AppColors.white,
          activeControlsWidgetColor: AppColors.primary,
          statusBarLight: false,
          navBarLight: false,
          backgroundColor: AppColors.black87,
          cropFrameColor: AppColors.primary,
          cropGridColor: AppColors.white.withValues(alpha: 0.55),
          cropStyle: CropStyle.rectangle,
          lockAspectRatio: true,
          initAspectRatio: CropAspectRatioPreset.ratio16x9,
          hideBottomControls: false,
        ),
        IOSUiSettings(
          title: 'Crop cover',
          doneButtonTitle: 'Done',
          cancelButtonTitle: 'Cancel',
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
        ),
      ],
    );
  }
}
