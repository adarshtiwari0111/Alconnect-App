import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import '../controllers/business_controller.dart';
// import 'package:alconnect/models/BusinessModel.dart';
import 'package:flutter/material.dart';
import 'package:alconnect/app/theme/app_button_styles.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Owner view for reviewing and responding to collaboration requests.
class CollaborationRequestsScreen extends StatefulWidget {
  final String businessId;

  const CollaborationRequestsScreen({
    Key? key,
    required this.businessId,
  }) : super(key: key);

  @override
  State<CollaborationRequestsScreen> createState() =>
      _CollaborationRequestsScreenState();
}

class _CollaborationRequestsScreenState
    extends State<CollaborationRequestsScreen> {
  final BusinessController businessController = Get.find<BusinessController>();

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    await businessController.fetchCollaborationRequests(widget.businessId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          'Collaboration Requests',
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
              "assets/loader/loader.json",
              width: 150,
              height: 150,
            ),
          );
        }

        if (businessController.collaborationRequests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Iconsax.message_question,
                  size: 60,
                  color: AppColors.grey300,
                ),
                const SizedBox(height: 16),
                Text(
                  'No Collaboration Requests',
                  style: AppTextStyles.style(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.grey800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You don\'t have any pending requests',
                  style: AppTextStyles.style(
                    fontSize: 14,
                    color: AppColors.grey600,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _loadRequests,
          color: AppColors.white,
          backgroundColor: AppColors.info,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: businessController.collaborationRequests.length,
            itemBuilder: (context, index) {
              final request = businessController.collaborationRequests[index];

              return Card(
                color: AppColors.surface,
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // User Info
                      Row(
                        children: [
                          // User Avatar
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.grey200,
                            backgroundImage: request.userPhotoUrl.isNotEmpty
                                ? cachedNetworkImageProvider(request.userPhotoUrl)
                                : null,
                            child: request.userPhotoUrl.isEmpty
                                ? const Icon(
                                    Iconsax.user,
                                    color: AppColors.grey,
                                  )
                                : null,
                          ),

                          const SizedBox(width: 12),

                          // User Name and Status
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  request.userName,
                                  style: AppTextStyles.style(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(request.status)
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        request.status.toUpperCase(),
                                        style: AppTextStyles.style(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                          color:
                                              _getStatusColor(request.status),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      timeago.format(request.createdAt),
                                      style: AppTextStyles.style(
                                        fontSize: 12,
                                        color: AppColors.grey600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Message
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.grey50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.grey200,
                          ),
                        ),
                        child: Text(
                          request.message,
                          style: AppTextStyles.style(
                            fontSize: 14,
                            color: AppColors.grey800,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Action Buttons
                      if (request.status == 'pending')
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  final success = await businessController
                                      .updateCollaborationRequestStatus(
                                    widget.businessId,
                                    request.id,
                                    'rejected',
                                  );
                                  Get.snackbar(
                                    success ? 'Success' : 'Error',
                                    success
                                        ? 'Request rejected'
                                        : (businessController
                                                .lastErrorMessage.value ??
                                            'Failed to update request'),
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                },
                                style: AppButtonStyles.pillOutline(
                                  foregroundColor: AppColors.danger,
                                  borderColor: AppColors.danger,
                                ),
                                child: Text(
                                  'Reject',
                                  style: AppTextStyles.style(),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  final success = await businessController
                                      .updateCollaborationRequestStatus(
                                    widget.businessId,
                                    request.id,
                                    'accepted',
                                  );
                                  Get.snackbar(
                                    success ? 'Success' : 'Error',
                                    success
                                        ? 'Request accepted'
                                        : (businessController
                                                .lastErrorMessage.value ??
                                            'Failed to update request'),
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                },
                                style: AppButtonStyles.pillOutline(
                                  foregroundColor: AppColors.success,
                                  borderColor: AppColors.success,
                                ),
                                child: Text(
                                  'Accept',
                                  style: AppTextStyles.style(),
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.warning;
      case 'accepted':
        return AppColors.online;
      case 'rejected':
        return AppColors.danger;
      default:
        return AppColors.grey;
    }
  }
}



