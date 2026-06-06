import 'dart:async';

import 'package:get/get.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_pagination.dart';
import '../../../../core/contracts/service_contracts.dart';
import '../../../../core/network/cancellable_controller.dart';
import '../../../../core/utils/perf_metrics.dart';
import '../../data/services/notification_feed_composer.dart';
import '../../../../models/connection/connection_models.dart';

class NotificationController extends GetxController with CancellableRequests {
  final INotificationApiService _notificationService;
  final NotificationFeedComposer _feedComposer;

  NotificationController({
    required INotificationApiService notificationService,
    required NotificationFeedComposer feedComposer,
  })  : _notificationService = notificationService,
        _feedComposer = feedComposer;

  bool _hasLoadedNotifications = false;

  int _page = ApiPagination.initialPage;
  static const _limit = ApiPagination.defaultPageSize;

  final notifications = <AppNotificationModel>[].obs;
  final pendingRequests = <ConnectionRequestModel>[].obs;
  final isLoadingNotifications = false.obs;
  final isPaginatingNotifications = false.obs;
  final hasMoreNotifications = true.obs;
  final updatingNotificationIds = <String>[].obs;
  final unreadCount = 0.obs;

  void _logPerf(String message) {
    if (kDebugMode || kProfileMode) {
      debugPrint(message);
    }
  }

  void _syncUnreadCount() {
    unreadCount.value = notifications.where((notification) => !notification.isRead).length;
  }

  Future<void> ensureNotificationsLoaded() async {
    await fetchNotifications();
  }

  Future<void> fetchNotifications({
    bool forceRefresh = false,
    bool loadMore = false,
  }) async {
    if (loadMore) {
      if (isPaginatingNotifications.value || !hasMoreNotifications.value) {
        return;
      }

      final stopwatch = Stopwatch()..start();
      isPaginatingNotifications.value = true;
      try {
        final response = await _notificationService.getNotifications(
          page: _page,
          limit: _limit,
          cancelToken: requestCancelToken,
        );
        final pageData =
            NotificationFeedComposer.parseApiPage(response.data);
        _appendApiNotifications(pageData.notifications);
        hasMoreNotifications.value = pageData.hasMore;
        if (pageData.notifications.isNotEmpty) {
          _page++;
        } else {
          hasMoreNotifications.value = false;
        }
        _syncUnreadCount();
        _logPerf(
          '[PERF][NOTIFICATION][LOAD_MORE] page:${pageData.page} added:${pageData.notifications.length} total:${notifications.length} in ${stopwatch.elapsedMilliseconds}ms',
        );
      } catch (e) {
        if (isCancelledError(e)) return;
        hasMoreNotifications.value = false;
      } finally {
        isPaginatingNotifications.value = false;
      }
      return;
    }

    if (!forceRefresh && _hasLoadedNotifications) {
      return;
    }

    final stopwatch = Stopwatch()..start();

    try {
      isLoadingNotifications.value = true;
      _page = ApiPagination.initialPage;
      hasMoreNotifications.value = true;

      final results = await Future.wait<dynamic>([
        _notificationService.getNotifications(
          page: 1,
          limit: _limit,
          cancelToken: requestCancelToken,
        ),
        _feedComposer.fetchPendingRequests(cancelToken: requestCancelToken),
      ]);

      final notificationsResponse = results[0];
      final fetchedPendingRequests = results[1] as List<ConnectionRequestModel>;
      final composed = await _feedComposer.compose(
        notificationsResponse.data,
        pendingRequests: fetchedPendingRequests,
      );
      final pageData =
          NotificationFeedComposer.parseApiPage(notificationsResponse.data);

      pendingRequests.value = composed.pendingRequests;
      notifications.value = composed.notifications;
      unreadCount.value = composed.unreadCount;
      hasMoreNotifications.value = pageData.hasMore;
      _page = ApiPagination.initialPage + 1;

      _logPerf(
        '[PERF][NOTIFICATION][FETCH] total:${notifications.length} unread:${unreadCount.value} in ${stopwatch.elapsedMilliseconds}ms',
      );
      PerfMetrics.record(
        'notification.fetch_total',
        stopwatch.elapsed,
        context: 'total:${notifications.length}|unread:${unreadCount.value}',
      );

      _hasLoadedNotifications = true;
    } catch (e) {
      if (isCancelledError(e)) return;
      try {
        final fallbackPendingRequests =
            await _feedComposer.fetchPendingRequests(
          cancelToken: requestCancelToken,
        );
        pendingRequests.value = fallbackPendingRequests;
        notifications.value = NotificationFeedComposer.sortNewestFirst(
          fallbackPendingRequests
              .map(AppNotificationModel.fromRequest)
              .toList(),
        );
      } catch (_) {
        notifications.value = NotificationFeedComposer.sortNewestFirst(
          pendingRequests.map(AppNotificationModel.fromRequest).toList(),
        );
      }
      _syncUnreadCount();
      _logPerf(
        '[PERF][NOTIFICATION][FETCH_FALLBACK] total:${notifications.length} in ${stopwatch.elapsedMilliseconds}ms',
      );
      PerfMetrics.record(
        'notification.fetch_fallback',
        stopwatch.elapsed,
        context: 'total:${notifications.length}',
      );
    } finally {
      isLoadingNotifications.value = false;
    }
  }

  void _appendApiNotifications(List<AppNotificationModel> incoming) {
    if (incoming.isEmpty) return;

    final requestIds = pendingRequests
        .map((request) => request.id.trim())
        .where((id) => id.isNotEmpty)
        .toSet();
    final existingIds = notifications
        .map((notification) => notification.id.trim())
        .where((id) => id.isNotEmpty)
        .toSet();

    final filtered = incoming.where((notification) {
      final id = notification.id.trim();
      if (id.isNotEmpty && existingIds.contains(id)) {
        return false;
      }

      final requestId = notification.requestId.trim();
      if (requestId.isNotEmpty && requestIds.contains(requestId)) {
        return false;
      }

      return true;
    }).toList();

    if (filtered.isEmpty) return;

    notifications.value = NotificationFeedComposer.sortNewestFirst([
      ...notifications,
      ...filtered,
    ]);
  }

  Future<bool> markNotificationAsRead(String notificationId) async {
    final normalizedId = notificationId.trim();
    if (normalizedId.isEmpty) return false;
    if (updatingNotificationIds.contains(normalizedId)) return false;

    try {
      updatingNotificationIds.add(normalizedId);
      final response = await _notificationService.markNotificationAsRead(
        normalizedId,
        cancelToken: requestCancelToken,
      );
      final success = response.statusCode == 200 || response.statusCode == 204;

      if (success) {
        notifications.value = notifications.map((notification) {
          if (notification.id != normalizedId) return notification;
          return AppNotificationModel(
            id: notification.id,
            type: notification.type,
            chatId: notification.chatId,
            actorId: notification.actorId,
            actorName: notification.actorName,
            actorPhotoUrl: notification.actorPhotoUrl,
            message: notification.message,
            postImageUrl: notification.postImageUrl,
            jobId: notification.jobId,
            businessId: notification.businessId,
            requestId: notification.requestId,
            requestStatus: notification.requestStatus,
            isRead: true,
            createdAt: notification.createdAt,
          );
        }).toList();
        _syncUnreadCount();
      }

      return success;
    } catch (_) {
      return false;
    } finally {
      updatingNotificationIds.remove(normalizedId);
    }
  }

  Future<bool> markAllNotificationsAsRead() async {
    try {
      final response = await _notificationService.markAllNotificationsAsRead(
        cancelToken: requestCancelToken,
      );
      final success = response.statusCode == 200 || response.statusCode == 204;

      if (success) {
        notifications.value = notifications.map((notification) {
          return AppNotificationModel(
            id: notification.id,
            type: notification.type,
            chatId: notification.chatId,
            actorId: notification.actorId,
            actorName: notification.actorName,
            actorPhotoUrl: notification.actorPhotoUrl,
            message: notification.message,
            postImageUrl: notification.postImageUrl,
            jobId: notification.jobId,
            businessId: notification.businessId,
            requestId: notification.requestId,
            requestStatus: notification.requestStatus,
            isRead: true,
            createdAt: notification.createdAt,
          );
        }).toList();
        _syncUnreadCount();
      }

      return success;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteNotification(String notificationId) async {
    final normalizedId = notificationId.trim();
    if (normalizedId.isEmpty) return false;
    if (updatingNotificationIds.contains(normalizedId)) return false;

    try {
      updatingNotificationIds.add(normalizedId);
      final response = await _notificationService.deleteNotification(
        normalizedId,
        cancelToken: requestCancelToken,
      );
      final success = response.statusCode == 200 || response.statusCode == 204;

      if (success) {
        notifications.removeWhere((notification) => notification.id == normalizedId);
        _syncUnreadCount();
      }

      return success;
    } catch (_) {
      return false;
    } finally {
      updatingNotificationIds.remove(normalizedId);
    }
  }

  Future<bool> clearAllNotifications() async {
    try {
      final response = await _notificationService.clearAllNotifications(
        cancelToken: requestCancelToken,
      );
      final success = response.statusCode == 200 || response.statusCode == 204;

      if (success) {
        await fetchNotifications(forceRefresh: true);
        _syncUnreadCount();
      }

      return success;
    } catch (_) {
      return false;
    }
  }

  void removeMessageNotificationsForChat(String chatId) {
    final normalizedChatId = chatId.trim();
    if (normalizedChatId.isEmpty) return;

    final idsToRemove = notifications
        .where((notification) {
          final type = notification.type.toUpperCase();
          return type == 'MESSAGE' &&
              notification.chatId.trim() == normalizedChatId;
        })
        .map((notification) => notification.id)
        .where((id) => id.trim().isNotEmpty)
        .toList();

    if (idsToRemove.isEmpty) return;

    notifications.removeWhere((notification) => idsToRemove.contains(notification.id));
    _syncUnreadCount();

    for (final id in idsToRemove) {
      unawaited(_notificationService.deleteNotification(
        id,
        cancelToken: requestCancelToken,
      ));
    }
  }
}