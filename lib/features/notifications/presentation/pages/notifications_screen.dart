import 'dart:async';

import 'package:alconnect/core/utils/open_user_profile.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/features/connections/presentation/controllers/connection_controller.dart';
import 'package:alconnect/features/jobs/data/services/JobServices.dart';
import 'package:alconnect/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/models/connection/connection_models.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:alconnect/core/widgets/skeletons/feed_skeletons.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/utils/app_snackbar.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Notifications center, including connection-request actions.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final ConnectionController _connectionController =
      Get.find<ConnectionController>();
  final NotificationController _notificationController =
      Get.find<NotificationController>();

  NavigationController? get _navigationController =>
      Get.isRegistered<NavigationController>()
          ? Get.find<NavigationController>()
          : null;

  @override
  void initState() {
    super.initState();
    _notificationController.fetchNotifications(forceRefresh: true);
  }

  Future<void> _refresh() async {
    await _notificationController.fetchNotifications(forceRefresh: true);
  }

  bool _onNotificationsScroll(ScrollNotification notification) {
    if (notification.metrics.extentAfter > 200) return false;
    if (notification is! ScrollUpdateNotification &&
        notification is! ScrollEndNotification) {
      return false;
    }
    if (_notificationController.hasMoreNotifications.value &&
        !_notificationController.isPaginatingNotifications.value &&
        !_notificationController.isLoadingNotifications.value) {
      unawaited(_notificationController.fetchNotifications(loadMore: true));
    }
    return false;
  }

  Future<void> _markAllAsRead() async {
    final success = await _notificationController.markAllNotificationsAsRead();
    if (success) {
      AppSnackbar.success('All notifications marked as read');
    } else {
      AppSnackbar.error('Failed to mark all notifications as read');
    }
  }

  Future<void> _clearAll() async {
    final success = await _notificationController.clearAllNotifications();
    if (success) {
      AppSnackbar.success('All notifications cleared');
    } else {
      AppSnackbar.error('Failed to clear all notifications');
    }
  }

  Future<void> _markAsRead(AppNotificationModel notification) async {
    final success =
        await _notificationController.markNotificationAsRead(notification.id);
    if (success) {
      AppSnackbar.success('Notification marked as read');
    } else {
      AppSnackbar.error('Failed to mark notification as read');
    }
  }

  Future<void> _deleteNotification(AppNotificationModel notification) async {
    final success =
        await _notificationController.deleteNotification(notification.id);
    if (success) {
      AppSnackbar.success('Notification deleted');
    } else {
      AppSnackbar.error('Failed to delete notification');
    }
  }

  bool _isRequestNotification(AppNotificationModel notification) {
    final normalizedType = notification.type.toLowerCase();
    return normalizedType == 'connection_request' ||
        normalizedType == 'connection request' ||
        notification.requestStatus == ConnectionStatus.pending;
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return ListView(
      children: [
        const SizedBox(height: 160),
        Icon(
          Icons.notifications_none_rounded,
          size: 42,
          color: textSecondary,
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            'No notifications yet',
            style: AppTextStyles.textTheme.titleMedium?.copyWith(
              color: textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  String _routeForNotification(AppNotificationModel notification) {
    final normalizedType = notification.type.toUpperCase();

    switch (normalizedType) {
      case 'MESSAGE':
        return AppRoutes.inbox;
      case 'CONNECTION_REQUEST':
        return '/tab/network';
      case 'POST_CREATED':
      case 'POST_REACTION':
      case 'COMMENT':
        return '/tab/home';
      case 'JOB_CREATED':
      case 'JOB_APPLICATION':
        return '/tab/explore';
      case 'BUSINESS_INTEREST':
        return AppRoutes.businessInterests;
      default:
        return '/tab/home';
    }
  }

  void _openNavigationTab(int index) {
    _navigationController?.selectedIndex.value = index;

    if (Get.currentRoute != AppRoutes.navigation) {
      Get.offAllNamed(AppRoutes.navigation);
    }
  }

  Future<void> _onNotificationTap(AppNotificationModel notification) async {
    final destination = _routeForNotification(notification);

    if (!notification.isRead && notification.id.trim().isNotEmpty) {
      await _notificationController.markNotificationAsRead(notification.id);
    }

    if (destination == '/tab/network') {
      _openNavigationTab(1);
      return;
    }

    if (destination == '/tab/home') {
      _openNavigationTab(0);
      return;
    }

    if (destination == '/tab/explore') {
      _openNavigationTab(1);
      final jobId = notification.jobId.trim();
      if (jobId.isNotEmpty && Get.isRegistered<JobServices>()) {
        final job = await Get.find<JobServices>().getJobById(jobId);
        if (job != null) {
          await Get.toNamed(AppRoutes.jobDetails, arguments: job);
        }
      }
      return;
    }

    if (destination == AppRoutes.businessInterests) {
      final businessId = notification.businessId.trim();
      if (businessId.isNotEmpty) {
        await Get.toNamed(AppRoutes.businessInterests, arguments: businessId);
      }
      return;
    }

    if (Get.currentRoute != destination) {
      Get.toNamed(destination);
    }
  }

  Widget _buildNotificationItem(
    BuildContext context,
    AppNotificationModel notification,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    // final onPrimary = Theme.of(context).colorScheme.onPrimary;

    final isRequest = _isRequestNotification(notification);
    final hasActionableRequestId = notification.requestId.trim().isNotEmpty;
    final canManageNotification = notification.id.trim().isNotEmpty && !isRequest;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: () => _onNotificationTap(notification),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => openUserProfile(
                  notification.actorId,
                  name: notification.actorName.isEmpty
                      ? 'User'
                      : notification.actorName,
                  photoUrl: notification.actorPhotoUrl,
                ),
                child: CircleAvatar(
                  radius: 22,
                  backgroundImage: notification.actorPhotoUrl.isNotEmpty
                      ? cachedNetworkImageProvider(notification.actorPhotoUrl)
                      : null,
                  child: notification.actorPhotoUrl.isEmpty
                      ? const Icon(Icons.person, color: AppColors.primary)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                // TextSpan(
                                //   text: notification.actorName.isEmpty
                                //       ? 'Someone'
                                //       : notification.actorName,
                                //   style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                                //     fontWeight: notification.isRead
                                //         ? FontWeight.w600
                                //         : FontWeight.bold,
                                //     color: textPrimary,
                                //   ),
                                // ),
                                TextSpan(
                                  text: notification.message.isEmpty
                                      ? ' sent you a notification'
                                      : ' ${notification.message}',
                                  style: AppTextStyles.textTheme.bodyMedium?.copyWith(
                                    fontWeight: notification.isRead
                                        ? FontWeight.w400
                                        : FontWeight.w500,
                                    color: textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      timeago.format(notification.createdAt),
                      style: AppTextStyles.postMeta.copyWith(color: textSecondary),
                    ),
                    if (isRequest && hasActionableRequestId) ...[
                      const SizedBox(height: 12),
                      Obx(() {
                        final isUpdating = _connectionController
                            .updatingRequestIds
                            .contains(notification.requestId);

                        return Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: isUpdating
                                    ? null
                                    : () async {
                                        final success =
                                            await _connectionController
                                                .respondToRequest(
                                          notification.requestId,
                                          'accept',
                                        );
                                        if (success) {
                                          AppSnackbar.success(
                                              'Connection request accepted');
                                        } else {
                                          AppSnackbar.error(
                                            _connectionController
                                                    .lastErrorMessage.value ??
                                                'Failed to update request',
                                          );
                                        }
                                        if (success) {
                                          await _notificationController
                                              .fetchNotifications(
                                                  forceRefresh: true);
                                        }
                                      },
                                child: const Text('Accept'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: isUpdating
                                    ? null
                                    : () async {
                                        final success =
                                            await _connectionController
                                                .respondToRequest(
                                          notification.requestId,
                                          'reject',
                                        );
                                        if (success) {
                                          AppSnackbar.success(
                                              'Connection request declined');
                                        } else {
                                          AppSnackbar.error(
                                            _connectionController
                                                    .lastErrorMessage.value ??
                                                'Failed to update request',
                                          );
                                        }
                                        if (success) {
                                          await _notificationController
                                              .fetchNotifications(
                                                  forceRefresh: true);
                                        }
                                      },
                                child: const Text('Decline'),
                              ),
                            ),
                          ],
                        );
                      }),
                    ],
                  ],
                ),
              ),
              if (!isRequest && notification.postImageUrl.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: AppCachedImage(
                      imageUrl: notification.postImageUrl,
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                    ),
                  ),
                )
              else if (canManageNotification)
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'read') {
                      _markAsRead(notification);
                    } else if (value == 'delete') {
                      _deleteNotification(notification);
                    }
                  },
                  itemBuilder: (popupContext) => [
                    if (!notification.isRead)
                      PopupMenuItem<String>(
                        value: 'read',
                        child: Text(
                          'Mark as read',
                          style: TextStyle(
                            color: Theme.of(popupContext).colorScheme.onSurface,
                          ),
                        ),
                      ),
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Text(
                        'Delete',
                        style: TextStyle(
                          color: Theme.of(popupContext).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceMuted =
        isDark ? AppColors.darkSurfaceMuted : AppColors.lightSurfaceMuted;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Scaffold(
      backgroundColor: surfaceMuted,
      appBar: AppBar(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        title: Text(
          'Notifications',
          style: AppTextStyles.textTheme.titleMedium?.copyWith(
            color: textPrimary,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'mark_all_read') {
                _markAllAsRead();
              } else if (value == 'clear_all') {
                _clearAll();
              }
            },
            itemBuilder: (menuContext) => [
              PopupMenuItem<String>(
                value: 'mark_all_read',
                child: Text(
                  'Mark all as read',
                  style: TextStyle(
                    color: Theme.of(menuContext).colorScheme.onSurface,
                  ),
                ),
              ),
              PopupMenuItem<String>(
                value: 'clear_all',
                child: Text(
                  'Clear all',
                  style: TextStyle(
                    color: Theme.of(menuContext).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Obx(() {
          final notifications = _notificationController.notifications;
          final isLoading = _notificationController.isLoadingNotifications.value;

          if (isLoading && notifications.isEmpty) {
            return FeedSkeletons.notificationList();
          }

          if (notifications.isEmpty) {
            return _buildEmptyState(context);
          }

          return NotificationListener<ScrollNotification>(
            onNotification: _onNotificationsScroll,
            child: ListView.separated(
              itemCount: notifications.length +
                  (_notificationController.isPaginatingNotifications.value
                      ? 1
                      : 0),
              padding: const EdgeInsets.symmetric(vertical: 8),
              separatorBuilder: (_, __) => const SizedBox(height: 2),
              itemBuilder: (context, index) {
                if (index >= notifications.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }
                final notification = notifications[index];
                return _buildNotificationItem(context, notification);
              },
            ),
          );
        }),
      ),
    );
  }
}
