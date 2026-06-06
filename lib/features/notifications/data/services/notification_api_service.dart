import 'package:alconnect/core/constants/api_pagination.dart';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/network/api_cache_ttls.dart';
import 'package:dio/dio.dart' as dio show CancelToken, Response;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/contracts/service_contracts.dart';

class NotificationApiService implements INotificationApiService {
  final ApiService _apiService;

  NotificationApiService({required ApiService apiService})
      : _apiService = apiService;

  @override
  Future<dio.Response<dynamic>> getNotifications({
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    dio.CancelToken? cancelToken,
  }) {
    return _apiService.get(
      ApiConstants.urlGetNoti,
      queryParameters: {
        'page': page,
        'limit': limit,
      },
      cacheTtl: ApiCacheTtls.inbox,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<dio.Response<dynamic>> markAllNotificationsAsRead(
      {dio.CancelToken? cancelToken}) {
    return _apiService.patch(
      ApiConstants.urlMarkAsRead,
      {},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<dio.Response<dynamic>> markNotificationAsRead(String notificationId,
      {dio.CancelToken? cancelToken}) {
    final path = ApiConstants.withId(ApiConstants.urlReadNoti, notificationId);
    return _apiService.patch(path, {}, cancelToken: cancelToken);
  }

  @override
  Future<dio.Response<dynamic>> clearAllNotifications(
      {dio.CancelToken? cancelToken}) {
    return _apiService.delete(
      ApiConstants.urlClearAllNoti,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<dio.Response<dynamic>> deleteNotification(String notificationId,
      {dio.CancelToken? cancelToken}) {
    final path = ApiConstants.withId(ApiConstants.urlDeleteNoti, notificationId);
    return _apiService.delete(path, cancelToken: cancelToken);
  }
}
