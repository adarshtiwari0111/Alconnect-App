import 'dart:convert';
import 'dart:math';

import 'package:alconnect/core/constants/api_constants.dart';
import 'package:alconnect/core/error/api_backend_error.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/utils/network_errors.dart';
import 'package:alconnect/core/utils/perf_metrics.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:alconnect/app/routes/app_routes.dart';
import 'package:get/get.dart' hide Response, FormData;

class _CachedGetResponse {
  final Map<String, dynamic> data;
  final int statusCode;
  final DateTime expiresAt;

  const _CachedGetResponse({
    required this.data,
    required this.statusCode,
    required this.expiresAt,
  });
}

class ApiService {
  ApiService._internal({
    required ITokenService tokenService,
    required ITokenRefreshService refreshService,
  })  : _tokenService = tokenService,
        _refreshService = refreshService {
    _init();
  }

  factory ApiService({
    required ITokenService tokenService,
    required ITokenRefreshService refreshService,
  }) =>
      ApiService._internal(
        tokenService: tokenService,
        refreshService: refreshService,
      );

  late final Dio _dio;

  final ITokenService _tokenService;
  final ITokenRefreshService _refreshService;
  final Map<String, _CachedGetResponse> _getCache = {};

  Map<String, dynamic> _cloneMap(Map<String, dynamic>? input) {
    if (input == null) return <String, dynamic>{};
    return Map<String, dynamic>.from(
      jsonDecode(jsonEncode(input)) as Map<String, dynamic>,
    );
  }

  String _buildGetCacheKey(
    String path,
    Map<String, dynamic>? queryParameters,
  ) {
    if (queryParameters == null || queryParameters.isEmpty) {
      return path;
    }

    final normalizedEntries = queryParameters.entries
        .where((entry) => entry.value != null)
        .toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final normalizedMap = <String, dynamic>{};
    for (final entry in normalizedEntries) {
      normalizedMap[entry.key] = entry.value;
    }

    return '$path?${jsonEncode(normalizedMap)}';
  }

  void _clearGetCache() {
    _getCache.clear();
  }

  void clearCache() => _clearGetCache();

  /// Drops cached GET entries for [path] and its resource collection.
  ///
  /// e.g. mutating `/events/12` also invalidates `/events` list caches.
  void _invalidateCacheForMutation(String path) {
    final normalized = path.split('?').first;
    if (normalized.isEmpty) return;

    final segments =
        normalized.split('/').where((segment) => segment.isNotEmpty).toList();
    final prefixes = <String>{normalized};
    if (segments.isNotEmpty) {
      prefixes.add('/${segments.first}');
    }

    _getCache.removeWhere((key, _) {
      final keyPath = key.split('?').first;
      for (final prefix in prefixes) {
        if (keyPath == prefix || keyPath.startsWith('$prefix/')) {
          return true;
        }
      }
      return false;
    });
  }

  void _logPerf(String message) {
    if (kDebugMode || kProfileMode) {
      debugPrint(message);
    }
  }

  bool _shouldAttachAccessToken(RequestOptions options) {
    final path = options.path;
    return path != ApiConstants.firebaseAuth &&
        path != ApiConstants.refreshToken &&
        path != ApiConstants.urlEmailSendOtp &&
        path != ApiConstants.urlEmailVerifyOtp &&
        path != ApiConstants.urlOnboardingRoles;
  }

  String _generateRequestId() {
    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  void _logApiFailure(DioException error) {
    if (isRequestCancelled(error)) return;
    if (!kDebugMode) return;
    final backend = ApiBackendError.tryParse(error);
    final method = error.requestOptions.method;
    final uri = error.requestOptions.uri;
    final status = error.response?.statusCode;
    debugPrint(
      '[API_ERROR] $method $uri status=$status code=${backend?.code} '
      'requestId=${backend?.requestId} ${backend?.message ?? error.message}',
    );
  }

  /* =========================================================
     INITIALIZE DIO
  ========================================================== */

  void _init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 20),
        headers: {
          "Content-Type": "application/json",
          "X-App-Client": "v1alconnect-mobile"
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        /* =========================
           ATTACH TOKEN TO REQUEST
        ========================== */
        onRequest: (options, handler) async {
          if (_shouldAttachAccessToken(options)) {
            // Proactively refresh if the access token is already expired
            if (await _tokenService.isAccessTokenExpired()) {
              final refreshed = await _refreshService.refreshToken();
              if (refreshed != null && refreshed["accessToken"] != null) {
                options.headers["Authorization"] =
                    "Bearer ${refreshed["accessToken"]}";
              } else if (await _tokenService.isLoggedIn()) {
                final accessToken = await _tokenService.getAccessToken();
                if (accessToken != null && accessToken.isNotEmpty) {
                  options.headers["Authorization"] = "Bearer $accessToken";
                }
                handler.next(options);
                return;
              } else {
                _forceLogout();
                return handler.reject(
                  DioException(
                    requestOptions: options,
                    error: 'Session expired. Please log in again.',
                    type: DioExceptionType.cancel,
                  ),
                );
              }
            } else {
              final accessToken = await _tokenService.getAccessToken();
              if (accessToken != null && accessToken.isNotEmpty) {
                options.headers["Authorization"] = "Bearer $accessToken";
              } else {
                options.headers.remove("Authorization");
              }
            }
          } else {
            options.headers.remove("Authorization");
          }

          options.headers['X-Request-Id'] = _generateRequestId();

          handler.next(options);
        },

        /* =========================
           HANDLE RESPONSE ERROR
        ========================== */
        onError: (DioException error, handler) async {
          final requestOptions = error.requestOptions;
          final hasRetried =
              requestOptions.extra['retried_after_refresh'] == true;

          if (error.response?.statusCode == 401 && !hasRetried) {
            try {
              final refreshed = await _refreshService.refreshToken();

              if (refreshed != null && refreshed["accessToken"] != null) {
                final newToken = refreshed["accessToken"];

                requestOptions.headers["Authorization"] = "Bearer $newToken";
                requestOptions.extra['retried_after_refresh'] = true;

                final response = await _dio.fetch(requestOptions);
                return handler.resolve(response);
              }
            } catch (e) {
              if (kDebugMode) debugPrint("Token refresh failed: $e");
            }

            if (!await _tokenService.isLoggedIn()) {
              _forceLogout();
            }
          } else if (isNetworkError(error)) {
            if (kDebugMode) {
              debugPrint('[API] Network error — session preserved');
            }
          }

          _logApiFailure(error);
          return handler.next(error);
        },
      ),
    );
  }

  /* =========================================================
     SESSION EXPIRY
  ========================================================== */

  void _forceLogout() {
    Get.offAllNamed(AppRoutes.login);
  }

  /* =========================================================
     GENERIC API METHODS
  ========================================================== */

  Future<Response<Map<String, dynamic>>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Duration cacheTtl = Duration.zero,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    final stopwatch = Stopwatch()..start();
    final now = DateTime.now();
    final canUseCache = cacheTtl > Duration.zero;
    final cacheKey = _buildGetCacheKey(path, queryParameters);

    if (canUseCache && !forceRefresh) {
      final cached = _getCache[cacheKey];
      if (cached != null && cached.expiresAt.isAfter(now)) {
        PerfMetrics.record(
          'api.get.cache_hit',
          stopwatch.elapsed,
          context: path,
        );
        _logPerf(
          '[PERF][CACHE_HIT][GET] $path in ${stopwatch.elapsedMilliseconds}ms',
        );
        return Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(
            path: path,
            queryParameters: queryParameters,
          ),
          statusCode: cached.statusCode,
          data: _cloneMap(cached.data),
        );
      }
    }

    Response<Map<String, dynamic>> response;
    if (queryParameters != null) {
      response = await _dio.get(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
      );
    } else {
      response = await _dio.get(
        path,
        cancelToken: cancelToken,
      );
    }

    if (canUseCache && response.statusCode != null) {
      final statusCode = response.statusCode!;
      if (statusCode >= 200 && statusCode < 300) {
        _getCache[cacheKey] = _CachedGetResponse(
          data: _cloneMap(response.data),
          statusCode: statusCode,
          expiresAt: DateTime.now().add(cacheTtl),
        );
      }
    }

    PerfMetrics.record(
      'api.get.network',
      stopwatch.elapsed,
      context: path,
    );
    _logPerf(
      '[PERF][NETWORK][GET] $path in ${stopwatch.elapsedMilliseconds}ms',
    );

    return response;
  }

  Future<Response<Map<String, dynamic>>> post(
    String path,
    dynamic data, {
    CancelToken? cancelToken,
  }) async {
    _invalidateCacheForMutation(path);
    if (kDebugMode) {
      debugPrint("POST → $path");
      debugPrint("DATA → $data");
    }

    Response<Map<String, dynamic>> response;

    if (data == null) {
      response = await _dio.post(
        path,
        cancelToken: cancelToken,
      );
    } else {
      response = await _dio.post(
        path,
        data: data,
        cancelToken: cancelToken,
      );
    }

    return response;
  }

  Future<Response<Map<String, dynamic>>> put(
    String path,
    dynamic data, {
    CancelToken? cancelToken,
  }) async {
    _invalidateCacheForMutation(path);
    Response<Map<String, dynamic>> response = await _dio.put(
      path,
      data: data,
      cancelToken: cancelToken,
    );
    return response;
  }

  Future<Response<Map<String, dynamic>>> patch(
    String path,
    dynamic data, {
    CancelToken? cancelToken,
  }) async {
    _invalidateCacheForMutation(path);
    Response<Map<String, dynamic>> response = await _dio.patch(
      path,
      data: data,
      cancelToken: cancelToken,
    );
    return response;
  }

  Future<Response<Map<String, dynamic>>> delete(
    String path, {
    dynamic data,
    CancelToken? cancelToken,
  }) async {
    _invalidateCacheForMutation(path);
    Response<Map<String, dynamic>> response = await _dio.delete(
      path,
      data: data,
      cancelToken: cancelToken,
    );
    return response;
  }

  Future<Response<Map<String, dynamic>>> postFormData(
    String path,
    FormData formData, {
    CancelToken? cancelToken,
  }) async {
    _invalidateCacheForMutation(path);
    Response<Map<String, dynamic>> response = await _dio.post(
      path,
      data: formData,
      options: Options(
        contentType: "multipart/form-data",
      ),
      cancelToken: cancelToken,
    );
    return response;
  }
}
