import '../../../../core/constants/api_pagination.dart';
import '../../../../core/contracts/service_contracts.dart';
import '../../../../core/utils/perf_metrics.dart';
import '../../../../models/connection/connection_models.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart';

class NotificationFeedResult {
  final List<AppNotificationModel> notifications;
  final List<ConnectionRequestModel> pendingRequests;

  const NotificationFeedResult({
    required this.notifications,
    required this.pendingRequests,
  });

  int get unreadCount => notifications.where((n) => !n.isRead).length;
}

class NotificationPageData {
  final List<AppNotificationModel> notifications;
  final int total;
  final int page;
  final int limit;
  final int pages;

  const NotificationPageData({
    required this.notifications,
    required this.total,
    required this.page,
    required this.limit,
    required this.pages,
  });

  bool get hasMore => page < pages;
}

class NotificationFeedComposer {
  final IConnectionService _connectionService;

  NotificationFeedComposer({required IConnectionService connectionService})
      : _connectionService = connectionService;

  static int compareNewestFirst(
    AppNotificationModel a,
    AppNotificationModel b,
  ) {
    final byTime = b.createdAt.compareTo(a.createdAt);
    if (byTime != 0) return byTime;
    return b.id.compareTo(a.id);
  }

  static List<AppNotificationModel> sortNewestFirst(
    List<AppNotificationModel> items,
  ) {
    final sorted = List<AppNotificationModel>.from(items);
    sorted.sort(compareNewestFirst);
    return sorted;
  }

  void _logPerf(String message) {
    if (kDebugMode || kProfileMode) {
      debugPrint(message);
    }
  }

  List<dynamic> _extractList(
    dynamic data, {
    List<String> keys = const ['data', 'items', 'notifications', 'requests'],
  }) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final key in keys) {
        final value = data[key];
        if (value is List) return value;
      }
      final nestedData = data['data'];
      if (nestedData is Map<String, dynamic>) {
        for (final key in keys) {
          final value = nestedData[key];
          if (value is List) return value;
        }
      }
    }
    return const [];
  }

  static Map<String, dynamic>? _unwrapPayload(dynamic data) {
    if (data is Map<String, dynamic>) {
      final nested = data['data'];
      if (nested is Map<String, dynamic>) {
        return nested;
      }
      return data;
    }
    return null;
  }

  static NotificationPageData parseApiPage(dynamic responseData) {
    final payload = _unwrapPayload(responseData) ?? <String, dynamic>{};
    final notificationsJson = _extractListStatic(
      payload,
      keys: const ['notifications', 'data', 'items'],
    );

    final notifications = notificationsJson
        .whereType<Map<String, dynamic>>()
        .map(AppNotificationModel.fromJson)
        .toList();

    int readInt(dynamic value, int fallback) {
      if (value is num) return value.toInt();
      return fallback;
    }

    final page = readInt(payload['page'], ApiPagination.initialPage);
    final limit = readInt(payload['limit'], ApiPagination.defaultPageSize);
    final total = readInt(payload['total'], notifications.length);
    final pages = readInt(
      payload['pages'],
      total <= 0 ? 1 : ((total + limit - 1) / limit).ceil(),
    );

    return NotificationPageData(
      notifications: notifications,
      total: total,
      page: page,
      limit: limit,
      pages: pages,
    );
  }

  static List<dynamic> _extractListStatic(
    dynamic data, {
    List<String> keys = const ['data', 'items', 'notifications', 'requests'],
  }) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final key in keys) {
        final value = data[key];
        if (value is List) return value;
      }
      final nestedData = data['data'];
      if (nestedData is Map<String, dynamic>) {
        for (final key in keys) {
          final value = nestedData[key];
          if (value is List) return value;
        }
      }
    }
    return const [];
  }

  bool _isConnectionNotificationType(String type) {
    final normalized = type.trim().toLowerCase();
    return normalized == 'connection_request' ||
        normalized == 'connection request';
  }

  Future<List<ConnectionRequestModel>> fetchPendingRequests({
    CancelToken? cancelToken,
  }) async {
    final stopwatch = Stopwatch()..start();
    final requestsResponse = await _connectionService.getRequests(
      cancelToken: cancelToken,
    );

    final requestsJson = _extractList(
      requestsResponse.data,
      keys: const ['requests', 'data', 'invitations', 'items'],
    );

    final pendingRequests = requestsJson
        .whereType<Map<String, dynamic>>()
        .map(ConnectionRequestModel.fromJson)
        .where((request) => request.status == ConnectionStatus.pending)
        .toList();

    _logPerf(
      '[PERF][NOTIFICATION][PENDING_REQUESTS] ${pendingRequests.length} items in ${stopwatch.elapsedMilliseconds}ms',
    );
    PerfMetrics.record(
      'notification.pending_requests',
      stopwatch.elapsed,
      context: 'count:${pendingRequests.length}',
    );

    return pendingRequests;
  }

  Future<NotificationFeedResult> compose(
    dynamic notificationsResponseData, {
    List<ConnectionRequestModel>? pendingRequests,
  }) async {
    final stopwatch = Stopwatch()..start();
    final resolvedPendingRequests =
        pendingRequests ?? await fetchPendingRequests();

    final notificationsJson = _extractList(
      notificationsResponseData,
      keys: const ['notifications', 'data', 'items'],
    );

    final apiNotifications = notificationsJson
        .whereType<Map<String, dynamic>>()
        .map(AppNotificationModel.fromJson)
        .toList();

    final requestNotifications =
      resolvedPendingRequests.map(AppNotificationModel.fromRequest).toList();

    final requestIds = requestNotifications
        .map((notification) => notification.requestId.trim())
        .where((id) => id.isNotEmpty)
        .toSet();

    final filteredApiNotifications = apiNotifications.where((notification) {
      if (!_isConnectionNotificationType(notification.type)) {
        return true;
      }

      final requestId = notification.requestId.trim();
      if (requestId.isEmpty) {
        return false;
      }

      return !requestIds.contains(requestId);
    }).toList();

    final merged = <AppNotificationModel>[
      ...requestNotifications,
      ...filteredApiNotifications,
    ];

    final seenKeys = <String>{};
    final deduped = merged.where((notification) {
      final id = notification.id.trim();
      final key = id.isNotEmpty
          ? 'id:$id'
          : 'sig:${notification.type.toLowerCase()}|${notification.actorName.toLowerCase()}|${notification.message.toLowerCase()}|${notification.createdAt.millisecondsSinceEpoch ~/ 60000}';

      if (seenKeys.contains(key)) {
        return false;
      }

      seenKeys.add(key);
      return true;
    }).toList();

    _logPerf(
      '[PERF][NOTIFICATION][COMPOSE] api:${apiNotifications.length} pending:${resolvedPendingRequests.length} final:${deduped.length} in ${stopwatch.elapsedMilliseconds}ms',
    );
    PerfMetrics.record(
      'notification.compose',
      stopwatch.elapsed,
      context:
          'api:${apiNotifications.length}|pending:${resolvedPendingRequests.length}|final:${deduped.length}',
    );

    return NotificationFeedResult(
      notifications: sortNewestFirst(deduped),
      pendingRequests: resolvedPendingRequests,
    );
  }
}
