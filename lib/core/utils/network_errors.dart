import 'dart:io';

import 'package:dio/dio.dart';

/// Returns true when [error] indicates connectivity loss, not auth failure.
bool isNetworkError(Object? error) {
  if (error is SocketException) return true;
  if (error is HttpException) return true;

  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.unknown:
        return error.error is SocketException ||
            error.error is HttpException;
      default:
        break;
    }
  }

  final message = error.toString().toLowerCase();
  return message.contains('socketexception') ||
      message.contains('failed host lookup') ||
      message.contains('network is unreachable') ||
      message.contains('connection closed') ||
      message.contains('connection reset') ||
      message.contains('connection timed out') ||
      message.contains('no address associated with hostname');
}

bool isAuthHttpStatus(int? statusCode) {
  return statusCode == 401 || statusCode == 403;
}

/// Returns true when [error] is a Dio request cancelled via [CancelToken].
bool isRequestCancelled(Object? error) {
  if (error is DioException) {
    return CancelToken.isCancel(error);
  }
  return false;
}
