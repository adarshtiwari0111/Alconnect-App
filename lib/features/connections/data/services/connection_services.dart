import 'package:alconnect/core/constants/api_pagination.dart';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/network/api_cache_ttls.dart';
import 'package:dio/dio.dart' as dio show CancelToken, Response;
import 'package:alconnect/core/constants/api_constants.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';

/// Connection/network API wrapper.
///
/// Handles suggestions, requests, user connections, and notification endpoints.
class ConnectionServices implements IConnectionService {
  final ApiService _apiService;

  ConnectionServices({required ApiService apiService})
      : _apiService = apiService;

  @override
  Future<dio.Response<dynamic>> getSuggestions({
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    String? search,
    dio.CancelToken? cancelToken,
  }) async {
    return _apiService.get(
      ApiConstants.urlConntionSuggesion,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
      },
      cacheTtl: (search != null && search.isNotEmpty)
          ? ApiCacheTtls.none
          : ApiCacheTtls.social,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<dio.Response<dynamic>> sendRequest(String userId,
      {dio.CancelToken? cancelToken}) async {
    return _apiService.post(
      ApiConstants.urlSendRequest,
      {'userId': userId},
      cancelToken: cancelToken,
    );
  }

  @override
  Future<dio.Response<dynamic>> getRequests({
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    dio.CancelToken? cancelToken,
  }) async {
    return _apiService.get(
      ApiConstants.urlGetRecivedRequests,
      queryParameters: {
        'page': page,
        'limit': limit,
      },
      cacheTtl: ApiCacheTtls.inbox,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<dio.Response<dynamic>> getSentRequests({
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    dio.CancelToken? cancelToken,
  }) async {
    return _apiService.get(
      ApiConstants.urlGetSentRequests,
      queryParameters: {
        'page': page,
        'limit': limit,
      },
      cacheTtl: ApiCacheTtls.inbox,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<dio.Response<dynamic>> updateRequestStatus(
    String userId,
    String status, {
    dio.CancelToken? cancelToken,
  }) async {
    if (status == "accept") {
      return _apiService.patch(
        ApiConstants.urlAcceptRequest,
        {'userId': userId},
        cancelToken: cancelToken,
      );
    } else if (status == "cancel") {
      return _apiService.patch(
        ApiConstants.urlcancelRequest,
        {'userId': userId},
        cancelToken: cancelToken,
      );
    } else if (status == "reject") {
      return _apiService.patch(
        ApiConstants.urlrejectRequest,
        {'userId': userId},
        cancelToken: cancelToken,
      );
    } else if (status == "disconnect") {
      return _apiService.patch(
        ApiConstants.urlDisconnect,
        {'userId': userId},
        cancelToken: cancelToken,
      );
    } else if (status == "block") {
      return _apiService.patch(
        ApiConstants.urlBlock,
        {'userId': userId},
        cancelToken: cancelToken,
      );
    }
    throw ArgumentError("Invalid status: $status");
  }

  @override
  Future<dio.Response<dynamic>> getConnections({
    String? search,
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    dio.CancelToken? cancelToken,
  }) async {
    return _apiService.get(
      ApiConstants.urlGetConnection,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
      },
      cacheTtl: (search != null && search.isNotEmpty)
          ? ApiCacheTtls.none
          : ApiCacheTtls.social,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<dio.Response<dynamic>> getProfileNetwork(String userId,
      {dio.CancelToken? cancelToken}) async {
    return _apiService.get(
      '${ApiConstants.urlGetConnProf}/$userId',
      cacheTtl: ApiCacheTtls.social,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<dio.Response<dynamic>> sendProfileRequest(String userId,
      {dio.CancelToken? cancelToken}) async {
    return _apiService.patch(
      ApiConstants.urlSendRequest,
      {'userId': userId},
      cancelToken: cancelToken,
    );
  }
}
