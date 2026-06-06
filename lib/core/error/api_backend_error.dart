import 'package:dio/dio.dart';

/// Serializable API failure shape from Alconnect-be (`code`, `message`, `requestId`).
class ApiBackendError {
  const ApiBackendError({
    required this.message,
    this.statusCode,
    this.code,
    this.requestId,
  });

  final String message;
  final int? statusCode;
  final String? code;
  final String? requestId;

  static ApiBackendError? tryParse(DioException e) {
    final response = e.response;
    if (response == null) return null;

    final ridFromHeader = _headerRequestId(response);

    final data = response.data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final message = map['message'];
      if (message is String && message.trim().isNotEmpty) {
        var rid = map['requestId'] as String?;
        rid = rid?.trim();
        if (rid == null || rid.isEmpty) rid = ridFromHeader;

        return ApiBackendError(
          message: message.trim(),
          statusCode: response.statusCode,
          code: map['code'] as String?,
          requestId: rid,
        );
      }
    }

    if (ridFromHeader != null) {
      return ApiBackendError(
        message: e.message ?? 'Request failed',
        statusCode: response.statusCode,
        requestId: ridFromHeader,
      );
    }

    return null;
  }

  static String? _headerRequestId(Response response) {
    final v =
        response.headers.value('x-request-id') ??
        response.headers.value('X-Request-Id');
    final trimmed = v?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }
}
