import 'package:dio/dio.dart';
import 'package:alconnect/core/constants/api_constants.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';

/// Refresh-token coordinator that deduplicates parallel refresh calls.
class TokenRefreshService implements ITokenRefreshService {
  TokenRefreshService({Dio? dio, required ITokenService tokenService})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                contentType: 'application/json',
              ),
            ),
        _tokenService = tokenService;

  final Dio _dio;
  final ITokenService _tokenService;

  Future<Map<String, String>?>? _refreshFuture;

  /* ---------------------------------------------------------
     Public Refresh Method
  ---------------------------------------------------------- */

  @override
  Future<Map<String, String>?> refreshToken() async {
    // If refresh already in progress → wait for it
    if (_refreshFuture != null) {
      return _refreshFuture;
    }

    _refreshFuture = _performRefresh();

    final result = await _refreshFuture;
    _refreshFuture = null;

    return result;
  }

  /* ---------------------------------------------------------
     Internal Refresh Logic
  ---------------------------------------------------------- */

  Future<Map<String, String>?> _performRefresh() async {
    try {
      final refreshToken = await _tokenService.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        return null;
      }

      final response = await _dio.post(
        ApiConstants.refreshToken,
        data: {"refreshToken": refreshToken},
      );

      if (response.statusCode != 200) {
        return null;
      }

      final data = response.data['data'];
      if (data == null || data is! Map<String, dynamic>) {
        return null;
      }

      final newAccessToken = data['accessToken'];
      final newRefreshToken = data['refreshToken'];

      if (newAccessToken == null || newRefreshToken == null) {
        return null;
      }

      await _tokenService.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );

      return {
        "accessToken": newAccessToken,
        "refreshToken": newRefreshToken,
      };
    } on DioException catch (e) {
      // If refresh token invalid → logout user
      if (e.response?.statusCode == 401) {
        await _tokenService.clearTokens();
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
