import 'dart:io';

import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/services/global_upload_service.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/features/posts/data/services/PostServices.dart';
import 'package:alconnect/features/posts/presentation/controllers/post_controller.dart';
import 'package:alconnect/features/posts/presentation/providers/new_post_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

class NewPostScreen extends StatelessWidget {
  const NewPostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NewPostProvider(
        imagePicker: ImagePicker(),
        uploadService: GlobalUploadService(),
        navigationController: Get.find<NavigationController>(),
        postController: Get.find<PostController>(),
        postServices: Get.find<PostServices>(),
      ),
      child: Consumer<NewPostProvider>(
        builder: (context, provider, _) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
      final surfaceMuted =
          isDark ? AppColors.darkSurfaceMuted : AppColors.lightSurfaceMuted;
      final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
      final textPrimary =
          isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
      final textSecondary =
          isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
      Future<void> showImageSourcePicker(BuildContext sheetContext) async {
        final provider = context.read<NewPostProvider>();
        final selected = await showModalBottomSheet<String>(
          context: sheetContext,
          backgroundColor: surface,
          builder: (context) {
            return SafeArea(
              child: Wrap(
                children: [
                  ListTile(
                    leading: const Icon(Icons.photo_library_outlined),
                    title: const Text('Choose from Gallery'),
                    onTap: () => Navigator.pop(context, 'gallery'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.camera_alt_outlined),
                    title: const Text('Take a Photo'),
                    onTap: () => Navigator.pop(context, 'camera'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.video_library_outlined),
                    title: const Text('Pick Video'),
                    onTap: () => Navigator.pop(context, 'video_gallery'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.videocam_outlined),
                    title: const Text('Record Video'),
                    onTap: () => Navigator.pop(context, 'video_camera'),
                  ),
                ],
              ),
            );
          },
        );

        if (selected == 'gallery') {
          await provider.pickImagesFromSource(ImageSource.gallery);
        } else if (selected == 'camera') {
          await provider.pickImagesFromSource(ImageSource.camera);
        } else if (selected == 'video_gallery') {
          await provider.pickVideoFromSource(ImageSource.gallery);
        } else if (selected == 'video_camera') {
          await provider.pickVideoFromSource(ImageSource.camera);
        }
      }

          final loading = Container(
            color: textPrimary.withValues(alpha: 0.08),
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border),
                ),
                padding: const EdgeInsets.all(12),
                child: Lottie.asset(
                  'assets/loader/loader.json',
                  width: 130,
                  height: 130,
                ),
              ),
            ),
          );

          return Stack(
            children: [
              Scaffold(
                resizeToAvoidBottomInset: true,
                backgroundColor: surfaceMuted,
                appBar: AppBar(
                  scrolledUnderElevation: 0,
                  backgroundColor: surface,
                  foregroundColor: textPrimary,
                  title: Text(
                    'New Post',
                    style: AppTextStyles.textTheme.titleMedium?.copyWith(
                      color: textPrimary,
                    ),
                  ),
                  actions: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: ElevatedButton(
                        onPressed: provider.isSubmitting
                            ? null
                            : provider.submitPost,
                        child: Text(
                          provider.isSubmitting ? 'Posting...' : 'Post',
                          style: AppTextStyles.textTheme.titleSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                body: Stack(
                  children: [
                    SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        children: [
                          provider.pickedImages.isEmpty
                              ? Container(width: double.infinity)
                              : SizedBox(
                                  height: 360,
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(12, 8, 12, 0),
                                    child: PageView(
                                      children: provider.pickedImages.map((image) {
                                        return Stack(
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              child: Container(
                                                width: double.infinity,
                                                decoration: BoxDecoration(
                                                  border: Border.all(
                                                    color: border,
                                                  ),
                                                  image: DecorationImage(
                                                    image: FileImage(
                                                      File(image.path),
                                                    ),
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              right: 15,
                                              bottom: 15,
                                              child: GestureDetector(
                                                  onTap: () =>
                                                      showImageSourcePicker(
                                                          context),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(10),
                                                    color: textPrimary
                                                        .withValues(alpha: 0.82),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Iconsax.gallery_add,
                                                        color: surface,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              right: 15,
                                              top: 15,
                                              child: GestureDetector(
                                                onTap: () =>
                                                    provider.removeImage(image),
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.all(8.0),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(10),
                                                    color: textPrimary
                                                        .withValues(alpha: 0.82),
                                                  ),
                                                  child: Image.asset(
                                                    'assets/images/close.png',
                                                    width: 15,
                                                    height: 15,
                                                    color: surface,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 8,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: border),
                              ),
                              child: TextField(
                                controller: provider.editingController,
                                maxLines: 20,
                                keyboardType: TextInputType.multiline,
                                style:
                                    AppTextStyles.textTheme.bodyLarge?.copyWith(
                                  color: textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Share your thoughts',
                                  hintStyle:
                                      AppTextStyles.textTheme.bodyMedium?.copyWith(
                                    color: textSecondary,
                                  ),
                                  contentPadding: const EdgeInsets.all(14),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ),
                          if (provider.pickedVideo != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12.0,
                                vertical: 6,
                              ),
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: border),
                                ),
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.play_circle_fill,
                                    color: AppColors.primary,
                                  ),
                                  title: Text(
                                    provider.pickedVideo!.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles
                                        .textTheme.bodyMedium
                                        ?.copyWith(
                                      color: textPrimary,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Video selected',
                                    style: AppTextStyles
                                        .textTheme.bodySmall
                                        ?.copyWith(
                                      color: textSecondary,
                                    ),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.close),
                                    onPressed: provider.removeVideo,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: surface,
                          border: Border(top: BorderSide(color: border)),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.link,
                                color: textSecondary,
                              ),
                              onPressed: () {},
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.photo_outlined,
                                color: AppColors.primary,
                              ),
                                onPressed: () => showImageSourcePicker(context),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.video_library_outlined,
                                color: AppColors.primary,
                              ),
                              onPressed: () =>
                                  provider.pickVideoFromSource(ImageSource.gallery),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (provider.isSubmitting) loading,
            ],
          );
        },
      ),
    );
  }
}