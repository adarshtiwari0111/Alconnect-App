import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/utils/open_user_profile.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/features/business/presentation/controllers/business_controller.dart';
import 'package:alconnect/features/business/presentation/widgets/business_feed_card.dart';
import 'package:alconnect/models/BusinessModel.dart';
import 'package:flutter/material.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Owner inbox for people who showed interest in a business.
class BusinessInterestsScreen extends StatefulWidget {
  final String businessId;

  const BusinessInterestsScreen({
    super.key,
    required this.businessId,
  });

  @override
  State<BusinessInterestsScreen> createState() =>
      _BusinessInterestsScreenState();
}

class _BusinessInterestsScreenState extends State<BusinessInterestsScreen> {
  final BusinessController businessController = Get.find<BusinessController>();

  @override
  void initState() {
    super.initState();
    _loadInterests();
  }

  Future<void> _loadInterests() async {
    await businessController.fetchBusinessInterests(widget.businessId);
  }

  void _openProfile(BusinessInterestModel interest) {
    if (interest.userId.isEmpty) return;
    openUserProfile(
      interest.userId,
      name: interest.userName.isNotEmpty
          ? interest.userName
          : 'Alumni member',
      photoUrl: interest.userPhotoUrl,
      headline: interest.userHeadline,
    );
  }

  Future<void> _startChat(BusinessInterestModel interest) async {
    if (interest.userId.isEmpty) return;

    final chat = await businessController.startChatFromInterest(
      widget.businessId,
      interest.userId,
    );
    if (chat == null || !mounted) return;

    await Get.toNamed(
      AppRoutes.chat,
      arguments: {'chat': chat},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'Business Interests',
          style: AppTextStyles.style(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Obx(() {
        if (businessController.isLoading.value) {
          return Center(
            child: Lottie.asset(
              'assets/loader/loader.json',
              width: 150,
              height: 150,
            ),
          );
        }

        if (businessController.businessInterests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Iconsax.heart,
                  size: 60,
                  color: AppColors.grey300,
                ),
                const SizedBox(height: 16),
                Text(
                  'No Interests Yet',
                  style: AppTextStyles.style(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.grey800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'When someone shows interest, it will appear here.',
                  style: AppTextStyles.style(
                    fontSize: 14,
                    color: AppColors.grey600,
                  ),
                ),
              ],
            ),
          );
        }

        final grouped = <String, List<BusinessInterestModel>>{};
        for (final interest in businessController.businessInterests) {
          grouped.putIfAbsent(interest.interestType, () => []).add(interest);
        }

        return RefreshIndicator(
          onRefresh: _loadInterests,
          color: AppColors.white,
          backgroundColor: AppColors.info,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: grouped.entries.map((entry) {
              final type = entry.key;
              final items = entry.value;
              final (bg, fg, icon) = BusinessFeedCard.chipStyleFor(type);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 16, color: fg),
                        const SizedBox(width: 8),
                        Text(
                          '$type · ${items.length}',
                          style: AppTextStyles.style(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...items.map(_interestCard),
                  const SizedBox(height: 20),
                ],
              );
            }).toList(),
          ),
        );
      }),
    );
  }

  Widget _interestCard(BusinessInterestModel interest) {
    return Obx(() {
      final isStartingChat =
          businessController.startingChatForUserId.value == interest.userId;

      return Card(
        color: AppColors.surface,
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: interest.userId.isEmpty ? null : () => _openProfile(interest),
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.grey200,
                      backgroundImage: interest.userPhotoUrl.isNotEmpty
                          ? cachedNetworkImageProvider(interest.userPhotoUrl)
                          : null,
                      child: interest.userPhotoUrl.isEmpty
                          ? const Icon(Iconsax.user, color: AppColors.grey)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            interest.userName.isNotEmpty
                                ? interest.userName
                                : 'Alumni member',
                            style: AppTextStyles.style(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (interest.userHeadline.isNotEmpty)
                            Text(
                              interest.userHeadline,
                              style: AppTextStyles.style(
                                fontSize: 13,
                                color: AppColors.grey600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          Text(
                            timeago.format(interest.createdAt),
                            style: AppTextStyles.style(
                              fontSize: 12,
                              color: AppColors.grey600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (interest.message.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.grey50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: Text(
                    interest.message,
                    style: AppTextStyles.style(
                      fontSize: 14,
                      color: AppColors.grey800,
                    ),
                  ),
                ),
              ],
              if (interest.userId.isNotEmpty) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openProfile(interest),
                        icon: const Icon(Icons.person_outline, size: 18),
                        label: const Text('View Profile'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: isStartingChat
                            ? null
                            : () => _startChat(interest),
                        icon: isStartingChat
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : const Icon(Icons.chat_bubble_outline, size: 18),
                        label: Text(isStartingChat ? 'Opening…' : 'Start Chat'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          disabledBackgroundColor:
                              AppColors.primary.withValues(alpha: 0.5),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}
