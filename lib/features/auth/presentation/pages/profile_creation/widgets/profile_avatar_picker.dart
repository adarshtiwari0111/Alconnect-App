import 'dart:io';

import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';

import 'profile_creation_ui.dart';

class ProfileAvatarPicker extends StatelessWidget {
  const ProfileAvatarPicker({
    super.key,
    required this.onTap,
    required this.pickedImage,
    required this.photoUrl,
  });

  final VoidCallback onTap;
  final CroppedFile? pickedImage;
  final String? photoUrl;

  ImageProvider _resolveImage() {
    if (pickedImage != null) {
      return FileImage(File(pickedImage!.path));
    }
    if (photoUrl != null && photoUrl != 'Nill') {
      return cachedNetworkImageProvider(photoUrl!) ??
          const AssetImage('assets/images/profile_1.jpeg');
    }
    return const AssetImage('assets/images/profile_1.jpeg');
  }

  @override
  Widget build(BuildContext context) {
    final theme = ProfileCreationTheme.of(context);

    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 52,
                backgroundColor: theme.surfaceMuted,
                backgroundImage: _resolveImage(),
              ),
            ),
            Positioned(
              right: 4,
              bottom: 4,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: theme.surface, width: 2),
                ),
                child: Icon(Icons.camera_alt, size: 16, color: theme.surface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
