import 'package:alconnect/core/constants/api_constants.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/network/api_cache_ttls.dart';
import 'package:alconnect/core/utils/network_errors.dart';
import 'package:dio/dio.dart' hide Response;
import 'package:dio/dio.dart' as dio show CancelToken, Response;
import 'package:flutter/foundation.dart';

/// Business API wrapper for CRUD operations and collaboration workflows.
class BusinessServices implements IBusinessService {
  BusinessServices({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  @override
  Future<dio.Response?> getAllBusinesses(
    int page,
    int limit, {
    String? search,
    String? industry,
    String? domain,
    String? stage,
    String? ownership,
    dio.CancelToken? cancelToken,
  }) async {
    try {
      final queryParameters = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.trim().isNotEmpty) {
        queryParameters['search'] = search.trim();
      }
      if (industry != null && industry.trim().isNotEmpty) {
        queryParameters['industry'] = industry.trim();
      }
      if (domain != null && domain.trim().isNotEmpty) {
        queryParameters['domain'] = domain.trim();
      }
      if (stage != null && stage.trim().isNotEmpty) {
        queryParameters['stage'] = stage.trim();
      }
      if (ownership != null && ownership.trim().isNotEmpty) {
        queryParameters['ownership'] = ownership.trim();
      }

      final hasFilters = (search != null && search.trim().isNotEmpty) ||
          (industry != null && industry.trim().isNotEmpty) ||
          (domain != null && domain.trim().isNotEmpty) ||
          (stage != null && stage.trim().isNotEmpty) ||
          ownership == 'mine';

      return await _apiService.get(
        ApiConstants.urlBusinesses,
        queryParameters: queryParameters,
        cacheTtl: hasFilters ? ApiCacheTtls.none : ApiCacheTtls.feed,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching businesses: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching businesses: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> getBusinessById(String businessId,
      {dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.get(
        ApiConstants.urlBusinessById(businessId),
        cacheTtl: ApiCacheTtls.detail,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching business: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching business: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> recordBusinessView(String businessId,
      {dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.post(
        ApiConstants.urlBusinessView(businessId),
        const {},
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error recording business view: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error recording business view: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> createBusiness(
    Map<String, dynamic> businessData, {
    dio.CancelToken? cancelToken,
  }) async {
    try {
      return await _apiService.post(
        ApiConstants.urlBusinesses,
        businessData,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error creating business: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error creating business: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> updateBusiness(
    String businessId,
    Map<String, dynamic> businessData, {
    dio.CancelToken? cancelToken,
  }) async {
    try {
      return await _apiService.put(
        ApiConstants.urlBusinessById(businessId),
        businessData,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error updating business: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error updating business: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> deleteBusiness(String businessId,
      {dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.delete(
        ApiConstants.urlBusinessById(businessId),
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error deleting business: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error deleting business: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> requestCollaboration(
    String businessId,
    String message, {
    dio.CancelToken? cancelToken,
  }) async {
    try {
      return await _apiService.post(
        ApiConstants.urlBusinessCollaborationRequests(businessId),
        {'message': message},
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error requesting collaboration: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error requesting collaboration: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> getCollaborationRequests(String businessId,
      {dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.get(
        ApiConstants.urlBusinessCollaborationRequests(businessId),
        cacheTtl: ApiCacheTtls.inbox,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching collaboration requests: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching collaboration requests: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> updateCollaborationRequestStatus(
    String businessId,
    String requestId,
    String status, {
    dio.CancelToken? cancelToken,
  }) async {
    try {
      return await _apiService.put(
        ApiConstants.urlBusinessCollaborationRequest(businessId, requestId),
        {'status': status},
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error updating collaboration request: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error updating collaboration request: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> getMyBusinesses({dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.get(
        ApiConstants.urlMyBusinesses,
        cacheTtl: ApiCacheTtls.userOwned,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching my businesses: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching my businesses: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> getCollaboratingBusinesses(
      {dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.get(
        ApiConstants.urlCollaboratingBusinesses,
        cacheTtl: ApiCacheTtls.userOwned,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching collaborating businesses: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching collaborating businesses: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> showInterest(
    String businessId,
    String interestType, {
    String message = '',
    dio.CancelToken? cancelToken,
  }) async {
    try {
      return await _apiService.post(
        ApiConstants.urlBusinessInterest(businessId),
        {
          'interestType': interestType,
          if (message.isNotEmpty) 'message': message,
        },
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error showing interest: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error showing interest: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> getBusinessInterests(String businessId,
      {dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.get(
        ApiConstants.urlBusinessInterests(businessId),
        cacheTtl: ApiCacheTtls.inbox,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching business interests: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching business interests: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> getMyInterestsForBusiness(String businessId,
      {dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.get(
        ApiConstants.urlMyBusinessInterests(businessId),
        cacheTtl: ApiCacheTtls.inbox,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching my business interests: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('Error fetching my business interests: $e');
      return null;
    }
  }

  @override
  Future<dio.Response?> startChatFromBusinessInterest(
    String businessId,
    String participantUserId, {
    dio.CancelToken? cancelToken,
  }) async {
    try {
      return await _apiService.post(
        ApiConstants.urlBusinessInterestStartChat(
          businessId,
          participantUserId,
        ),
        const {},
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) {
        debugPrint('Error starting chat from business interest: $e');
      }
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) {
        debugPrint('Error starting chat from business interest: $e');
      }
      return null;
    }
  }
}
