import 'package:alconnect/app/theme/app_text_styles.dart';
import '../controllers/business_controller.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/models/BusinessModel.dart';
import 'package:flutter/material.dart';
import 'package:alconnect/app/theme/app_button_styles.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/business_cover_image.dart';
import '../widgets/business_feed_card.dart';
import '../widgets/show_business_interest_sheet.dart';

/// Detailed business profile screen with owner/collaboration actions.
class BusinessDetailsScreen extends StatefulWidget {
  final String businessId;

  const BusinessDetailsScreen({
    super.key,
    required this.businessId,
  });

  @override
  State<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends State<BusinessDetailsScreen> {
  final BusinessController businessController = Get.find<BusinessController>();
  final NavigationController navigationController =
      Get.find<NavigationController>();

  Future<void> _loadBusinessDetails() async {
    await businessController.getBusinessDetails(widget.businessId);
    await businessController.recordBusinessView(widget.businessId);

    final business = businessController.selectedBusiness.value;
    final currentUser = navigationController.currentUser.value;
    if (business != null &&
        currentUser != null &&
        business.ownerId != currentUser.id) {
      await businessController.loadMyInterestsForBusiness(widget.businessId);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadBusinessDetails();
  }

  Future<void> _openShowInterest(BusinessModel business) async {
    await businessController.loadMyInterestsForBusiness(business.id);
    if (!mounted) return;

    final sent = businessController.sentInterestsFor(business.id);
    final result = await showBusinessInterestSheet(
      context: context,
      business: business,
      sentInterestTypes: sent,
      onSubmit: (type, message) => businessController.showInterest(
        business.id,
        type,
        message: message,
      ),
    );

    if (!mounted) return;

    if (result == true) {
      Get.snackbar(
        'Interest sent',
        'Your interest was sent to the business owner.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } else {
      final error = businessController.lastErrorMessage.value;
      if (error != null && error.isNotEmpty) {
        Get.snackbar(
          'Could not send interest',
          error,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      }
    }
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete Business',
          style: AppTextStyles.style(
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this business? This action cannot be undone.',
          style: AppTextStyles.style(
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTextStyles.style(
                color: AppColors.grey700,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              final success =
                  await businessController.deleteBusiness(widget.businessId);

              if (success) {
                Navigator.pop(context); // Return to previous screen
                Get.snackbar(
                  'Success',
                  'Business deleted',
                  snackPosition: SnackPosition.BOTTOM,
                  duration: const Duration(seconds: 2),
                );
              } else {
                Get.snackbar(
                  'Error',
                  businessController.lastErrorMessage.value ??
                      'Failed to delete business',
                  snackPosition: SnackPosition.BOTTOM,
                  duration: const Duration(seconds: 2),
                );
              }
            },
            style: AppButtonStyles.pillOutline(
              foregroundColor: AppColors.danger,
              borderColor: AppColors.danger,
            ),
            child: Text(
              'Delete',
              style: AppTextStyles.style(),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      Get.snackbar(
        'Error',
        'Could not launch $url',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Obx(() {
        if (businessController.isLoading.value) {
          return Center(
            child: Lottie.asset(
              "assets/loader/loader.json",
              width: 150,
              height: 150,
            ),
          );
        }

        if (businessController.selectedBusiness.value == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Iconsax.warning_2,
                  size: 60,
                  color: AppColors.dangerLight,
                ),
                const SizedBox(height: 16),
                Text(
                  'Business not found',
                  style: AppTextStyles.style(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'The business you are looking for does not exist',
                  style: AppTextStyles.style(
                    fontSize: 14,
                    color: AppColors.grey600,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Go Back',
                    style: AppTextStyles.style(),
                  ),
                ),
              ],
            ),
          );
        }

        final business = businessController.selectedBusiness.value!;
        final currentUser = navigationController.currentUser.value;

        final bool isOwner =
            currentUser != null && business.ownerId == currentUser.id;

        final bool isCollaborator = currentUser != null &&
            (business.collaborators).contains(currentUser.id);

        return CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: AppColors.surface,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: AppColors.surface),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                if (isOwner)
                  IconButton(
                    icon: Icon(Iconsax.edit, color: AppColors.surface),
                    onPressed: () {
                      Get.toNamed(
                        AppRoutes.businessEdit,
                        arguments: business,
                      )?.then((_) => _loadBusinessDetails());
                    },
                  ),
                if (isOwner)
                  IconButton(
                    icon: Icon(Iconsax.trash, color: AppColors.surface),
                    onPressed: _showDeleteConfirmationDialog,
                  ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Cover Image
                    BusinessCoverImage(
                      coverUrl: business.coverImageUrl,
                      fallbackUrl: business.logoUrl,
                      fit: BoxFit.cover,
                      iconSize: 60,
                    ),
                    // Gradient overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.transparent,
                            AppColors.textPrimary.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                    ),
                    // Business name at bottom
                    Positioned(
                      bottom: 16,
                      left: 16,
                      right: 16,
                      child: Row(
                        children: [
                          // Logo
                          BusinessLogoImage(
                            logoUrl: business.logoUrl,
                            size: 60,
                            borderRadius: 8,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        business.name,
                                        style: AppTextStyles.style(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.white,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (business.isVerified)
                                      const Icon(
                                        Icons.verified,
                                        color: AppColors.info,
                                        size: 20,
                                      ),
                                  ],
                                ),
                                Text(
                                  business.displayIndustrySubtitle,
                                  style: AppTextStyles.style(
                                    fontSize: 14,
                                    color: AppColors.surface.withValues(alpha: 0.85),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Owner info
                    Row(
                      children: [
                        const Icon(
                          Iconsax.user,
                          size: 16,
                          color: AppColors.grey600,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Owner: ${business.displayFounderName.isNotEmpty ? business.displayFounderName : business.ownerName}',
                            style: AppTextStyles.style(
                              fontSize: 14,
                              color: AppColors.grey600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (business.tagline.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        business.tagline,
                        style: AppTextStyles.style(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Description
                    Text(
                      'About',
                      style: AppTextStyles.style(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      business.displayDescription,
                      style: AppTextStyles.style(
                        fontSize: 14,
                        color: AppColors.grey800,
                      ),
                    ),

                    if (business.stage.isNotEmpty ||
                        business.domain.isNotEmpty ||
                        business.lookingFor.isNotEmpty ||
                        business.establishmentYear.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Business Details',
                        style: AppTextStyles.style(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (business.stage.isNotEmpty)
                        _detailRow(
                          icon: Iconsax.chart,
                          label: 'Stage',
                          value: business.stage,
                          valueColor: AppColors.primary,
                        ),
                      if (business.domain.isNotEmpty)
                        _detailRow(
                          icon: Iconsax.category,
                          label: 'Domain',
                          value: business.domain,
                        ),
                      if (business.establishmentYear.isNotEmpty)
                        _detailRow(
                          icon: Iconsax.calendar,
                          label: 'Founded',
                          value: business.establishmentYear,
                        ),
                      if (business.lookingFor.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Looking for',
                          style: AppTextStyles.style(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: business.lookingFor.map((tag) {
                            final (bg, fg, icon) =
                                BusinessFeedCard.chipStyleFor(tag);
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(icon, size: 13, color: fg),
                                  const SizedBox(width: 5),
                                  Text(
                                    tag,
                                    style: AppTextStyles.style(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: fg,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],

                    const SizedBox(height: 24),

                    // Contact Information
                    Text(
                      'Contact Information',
                      style: AppTextStyles.style(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Location
                    if (business.location.isNotEmpty)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Iconsax.location,
                          color: AppColors.grey700,
                        ),
                        title: Text(
                          business.location,
                          style: AppTextStyles.style(
                            fontSize: 14,
                          ),
                        ),
                      ),

                    // Website
                    if (business.website.isNotEmpty)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Iconsax.global,
                          color: AppColors.grey700,
                        ),
                        title: Text(
                          business.website,
                          style: AppTextStyles.style(
                            fontSize: 14,
                            color: AppColors.info,
                          ),
                        ),
                        onTap: () => _launchUrl(business.website),
                      ),

                    // Email
                    if (business.contactEmail.isNotEmpty)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Iconsax.message,
                          color: AppColors.grey700,
                        ),
                        title: Text(
                          business.contactEmail,
                          style: AppTextStyles.style(
                            fontSize: 14,
                          ),
                        ),
                        onTap: () =>
                            _launchUrl('mailto:${business.contactEmail}'),
                      ),

                    // Phone
                    if (business.contactPhone.isNotEmpty)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Iconsax.call,
                          color: AppColors.grey700,
                        ),
                        title: Text(
                          business.contactPhone,
                          style: AppTextStyles.style(
                            fontSize: 14,
                          ),
                        ),
                        onTap: () => _launchUrl('tel:${business.contactPhone}'),
                      ),

                    const SizedBox(height: 24),

                    // Tags
                    if (business.tags.isNotEmpty) ...[
                      Text(
                        'Tags',
                        style: AppTextStyles.style(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: business.tags
                            .map(
                              (tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.grey100,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.grey300,
                                  ),
                                ),
                                child: Text(
                                  '#$tag',
                                  style: AppTextStyles.style(
                                    fontSize: 14,
                                    color: AppColors.grey700,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Stats
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          icon: Iconsax.people,
                          label: 'Collaborators',
                          value: business.collaborationCount.toString(),
                        ),
                        _buildStatItem(
                          icon: Iconsax.eye,
                          label: 'Views',
                          value: business.viewCount.toString(),
                        ),
                        _buildStatItem(
                          icon: Iconsax.calendar,
                          label: 'Created',
                          value:
                              '${business.createdAt.day}/${business.createdAt.month}/${business.createdAt.year}',
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Action Buttons
                    if (isOwner) ...[
                      ElevatedButton.icon(
                        onPressed: () {
                          Get.toNamed(
                            AppRoutes.businessInterests,
                            arguments: business.id,
                          );
                        },
                        icon: const Icon(Iconsax.heart),
                        label: Text(
                          'View Interests',
                          style: AppTextStyles.style(),
                        ),
                        style: AppButtonStyles.pillOutline(
                          foregroundColor: AppColors.primary,
                          borderColor: AppColors.primary,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          Get.toNamed(
                            AppRoutes.collaborationRequests,
                            arguments: business.id,
                          );
                        },
                        icon: const Icon(Iconsax.message_question),
                        label: Text(
                          'Collaboration Requests',
                          style: AppTextStyles.style(),
                        ),
                        style: AppButtonStyles.pillOutline(
                          foregroundColor: AppColors.primary,
                          borderColor: AppColors.primary,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                    ] else if (!isCollaborator &&
                        business.lookingFor.isNotEmpty)
                      Obx(() {
                        final sent =
                            businessController.sentInterestsFor(business.id);
                        final allSent = business.lookingFor.every(sent.contains);
                        final label = allSent
                            ? 'Interest sent'
                            : (sent.isNotEmpty
                                ? 'Show more interest'
                                : 'Show Interest');

                        return ElevatedButton.icon(
                          onPressed: allSent
                              ? null
                              : () => _openShowInterest(business),
                          icon: Icon(allSent ? Iconsax.tick_circle : Iconsax.heart),
                          label: Text(
                            label,
                            style: AppTextStyles.style(),
                          ),
                          style: AppButtonStyles.pillOutline(
                            foregroundColor: allSent
                                ? AppColors.success
                                : AppColors.primary,
                            borderColor: allSent
                                ? AppColors.success
                                : AppColors.primary,
                            minimumSize: const Size(double.infinity, 50),
                          ),
                        );
                      })
                    else if (!isCollaborator)
                      const SizedBox.shrink()
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.info.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Iconsax.verify,
                              color: AppColors.info,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'You are a collaborator on this business',
                                style: AppTextStyles.style(
                                  fontSize: 14,
                                  color: AppColors.info,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTextStyles.style(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.style(
            fontSize: 12,
            color: AppColors.grey600,
          ),
        ),
      ],
    );
  }

  Widget _detailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: AppTextStyles.style(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.style(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
