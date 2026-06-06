import 'package:alconnect/core/constants/api_pagination.dart';
import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/network/api_cache_ttls.dart';
import 'package:alconnect/core/utils/network_errors.dart';
import 'package:alconnect/models/JobModel.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:alconnect/core/constants/api_constants.dart';

/// Job API wrapper for feed retrieval and posting jobs.
class JobServices {
  final ApiService _apiService;

  JobServices({required ApiService apiService})
      : _apiService = apiService;

  Future<Response?> getAllJobs({
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    String? search,
    String? location,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiService.get(
        ApiConstants.urlGetAllJobs,
        queryParameters: {
          'page': page,
          'limit': limit,
          if (search != null && search.isNotEmpty) 'search': search,
          if (location != null && location.isNotEmpty) 'location': location,
        },
        cacheTtl: (search != null && search.isNotEmpty)
            ? ApiCacheTtls.none
            : ApiCacheTtls.feed,
        cancelToken: cancelToken,
      );
      return response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('$e');
      return null;
    }
  }

  Future<Job?> getJobById(String jobId, {CancelToken? cancelToken}) async {
    try {
      final response = await _apiService.get(
        ApiConstants.urlGetJobById(jobId),
        cacheTtl: ApiCacheTtls.detail,
        cancelToken: cancelToken,
      );
      if (response.statusCode != 200) return null;

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final inner = data['data'];
        if (inner is Map<String, dynamic>) {
          return Job.fromJson(inner);
        }
        return Job.fromJson(data);
      }
      return null;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('$e');
      return null;
    }
  }

  Future<Response?> getJobsByCompany(String companyId,
      {CancelToken? cancelToken}) async {
    try {
      final response = await _apiService.get(
        '${ApiConstants.urlGetJobByCompany}/$companyId',
        cacheTtl: ApiCacheTtls.userOwned,
        cancelToken: cancelToken,
      );
      return response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('$e');
      return null;
    }
  }

  Future<Response?> createJob(
    Map<String, dynamic> jobData, {
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.urlCreateJob,
        jobData,
        cancelToken: cancelToken,
      );
      return response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('$e');
      return null;
    }
  }

  Future<Response?> updateJob(
    String jobId,
    Map<String, dynamic> jobData, {
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _apiService.put(
        ApiConstants.urlUpdateJob(jobId),
        jobData,
        cancelToken: cancelToken,
      );
      return response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('$e');
      return null;
    }
  }

  Future<Response?> applyToJob(String jobId, {CancelToken? cancelToken}) async {
    try {
      final response = await _apiService.post(
        ApiConstants.urlApplyToJob(jobId),
        {},
        cancelToken: cancelToken,
      );
      return response;
    } catch (e) {
      if (isRequestCancelled(e)) rethrow;
      if (kDebugMode) debugPrint('$e');
      return null;
    }
  }
}
