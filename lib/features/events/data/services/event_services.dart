import 'package:alconnect/core/constants/api_constants.dart';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/network/api_cache_ttls.dart';
import 'package:alconnect/core/utils/network_errors.dart';
import 'package:dio/dio.dart' as dio show CancelToken, Response;
import 'package:dio/dio.dart' hide Response;
import 'package:flutter/foundation.dart';

class EventServices {
  EventServices({required ApiService apiService}) : _apiService = apiService;

  final ApiService _apiService;

  Future<dio.Response?> getCategories({dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.get(
        ApiConstants.urlGetEventCategories,
        cacheTtl: ApiCacheTtls.reference,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('[EventServices] getCategories: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('[EventServices] getCategories: $e');
      return null;
    }
  }

  Future<dio.Response?> suggestCategory(
    Map<String, dynamic> data, {
    dio.CancelToken? cancelToken,
  }) async {
    try {
      return await _apiService.post(
        ApiConstants.urlSuggestCategory,
        data,
        cancelToken: cancelToken,
      );
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('[EventServices] suggestCategory: $e');
      return null;
    }
  }

  Future<dio.Response?> getAllEvents({
    int page = 1,
    int limit = 10,
    String? categorySlug,
    String? eventType,
    String? search,
    dio.CancelToken? cancelToken,
  }) async {
    try {
      final params = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };
      if (categorySlug != null) params['categorySlug'] = categorySlug;
      if (eventType != null) params['eventType'] = eventType;
      if (search != null && search.isNotEmpty) params['search'] = search;

      return await _apiService.get(
        ApiConstants.urlGetAllEvents,
        queryParameters: params,
        cacheTtl: (categorySlug != null ||
                eventType != null ||
                (search != null && search.isNotEmpty))
            ? ApiCacheTtls.none
            : ApiCacheTtls.feed,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('[EventServices] getAllEvents: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('[EventServices] getAllEvents: $e');
      return null;
    }
  }

  Future<dio.Response?> getEventById(String id,
      {dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.get(
        ApiConstants.urlGetEventById(id),
        cacheTtl: ApiCacheTtls.detail,
        cancelToken: cancelToken,
      );
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('[EventServices] getEventById: $e');
      return null;
    }
  }

  Future<dio.Response?> getMyEvents({dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.get(
        ApiConstants.urlGetMyEvents,
        cacheTtl: ApiCacheTtls.userOwned,
        cancelToken: cancelToken,
      );
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('[EventServices] getMyEvents: $e');
      return null;
    }
  }

  Future<dio.Response?> createEvent(
    Map<String, dynamic> data, {
    dio.CancelToken? cancelToken,
  }) async {
    try {
      return await _apiService.post(
        ApiConstants.urlCreateEvent,
        data,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('[EventServices] createEvent: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('[EventServices] createEvent: $e');
      return null;
    }
  }

  Future<dio.Response?> updateEvent(
    String eventId,
    Map<String, dynamic> data, {
    dio.CancelToken? cancelToken,
  }) async {
    try {
      return await _apiService.put(
        ApiConstants.urlUpdateEvent(eventId),
        data,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('[EventServices] updateEvent: $e');
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('[EventServices] updateEvent: $e');
      return null;
    }
  }

  Future<dio.Response?> registerEvent(String eventId,
      {dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.post(
        ApiConstants.urlRegisterEvent(eventId),
        {},
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      return null;
    }
  }

  Future<dio.Response?> cancelRegistration(String eventId,
      {dio.CancelToken? cancelToken}) async {
    try {
      return await _apiService.delete(
        ApiConstants.urlCancelEventReg(eventId),
        cancelToken: cancelToken,
      );
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      return null;
    }
  }

  Future<dio.Response?> sendTeamRequest(
    String eventId,
    Map<String, dynamic> data, {
    dio.CancelToken? cancelToken,
  }) async {
    try {
      return await _apiService.post(
        ApiConstants.urlSendTeamRequest(eventId),
        data,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      if (isRequestCancelled(e)) rethrow;
      return e.response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      return null;
    }
  }
}
