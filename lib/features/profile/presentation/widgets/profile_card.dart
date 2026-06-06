// import 'dart:convert';

// import 'package:alconnect/constants/url_api.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/models/connection/connection_models.dart';
// import 'package:alconnect/models/user/user_model.dart';
import 'package:alconnect/models/post/post_model.dart';
// import 'package:alconnect/controllers/navigation_controller.dart';
// import 'package:alconnect/services/AuthServices.dart';
// import 'package:alconnect/services/ConnectionServices.dart';
// import 'package:alconnect/widgets/TMainBackWidget.dart';
import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:image_cropper/image_cropper.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;

Widget buildStatColumn(String number, String label) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: [
        Text(
          number,
          style: AppTextStyles.textTheme.titleMedium?.copyWith(fontSize: 18),
        ),
        Text(
          label,
          style: AppTextStyles.postMeta.copyWith(fontSize: 14),
        ),
      ],
    ),
  );
}

Widget buildFollowersList(List<ConnectionUserModel> followers) {
  return SizedBox(
    height: 80,
    child: followers.isEmpty
        ? Center(
            child: Text(
              "No followers yet",
              style: AppTextStyles.postMeta.copyWith(fontSize: 14),
            ),
          )
        : ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: followers.length,
            itemBuilder: (context, index) {
              final follower = followers[index];
              final hasPhoto = follower.photoUrl.isNotEmpty &&
                  !follower.photoUrl.contains('Nill');

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: CircleAvatar(
                        radius: 28,
                        backgroundImage: hasPhoto
                            ? cachedNetworkImageProvider(follower.photoUrl)
                            : const AssetImage('assets/images/profile_1.jpeg')
                                as ImageProvider,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: 70,
                      child: Text(
                        follower.name.isEmpty ? 'User' : follower.name,
                        style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
  );
}

Widget buildPostsList(List<PostModel> selfPosts) {
  return SizedBox(
    height: 150,
    child: selfPosts.isEmpty
        ? Center(
            child: Text(
              "No posts yet",
              style: AppTextStyles.postMeta.copyWith(fontSize: 14),
            ),
          )
        : ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: selfPosts.length,
            itemBuilder: (context, index) {
              final post = selfPosts[index];
              final imageUrl =
                  post.postImages.isNotEmpty ? post.postImages.first : null;

              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? AppCachedImage(
                          imageUrl: imageUrl,
                          height: 150,
                          width: 120,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          height: 150,
                          width: 120,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            border: Border.all(color: AppColors.border),
                          ),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            post.description.isEmpty
                                ? "No image"
                                : post.description,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.postMeta.copyWith(
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                ),
              );
            },
          ),
  );
}
