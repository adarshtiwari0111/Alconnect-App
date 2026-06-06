import 'package:alconnect/core/utils/network_errors.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// Cancels in-flight Dio requests when a [GetxController] is disposed.
///
/// Use [requestCancelToken] for normal reads and pagination.
/// Use [beginOperation] for search/filter flows so a newer query cancels
/// the previous in-flight request without touching unrelated loads.
mixin CancellableRequests on GetxController {
  final CancelToken _requestCancelToken = CancelToken();
  final Map<String, CancelToken> _operationTokens = {};

  CancelToken get requestCancelToken => _requestCancelToken;

  bool isCancelledError(Object? error) => isRequestCancelled(error);

  /// Cancels any previous [key] request and returns a fresh token.
  CancelToken beginOperation(String key) {
    final previous = _operationTokens[key];
    if (previous != null && !previous.isCancelled) {
      previous.cancel('superseded');
    }
    final token = CancelToken();
    _operationTokens[key] = token;
    return token;
  }

  void _cancelAllOperations() {
    for (final token in _operationTokens.values) {
      if (!token.isCancelled) {
        token.cancel('controller disposed');
      }
    }
    _operationTokens.clear();
  }

  @override
  void onClose() {
    _cancelAllOperations();
    if (!_requestCancelToken.isCancelled) {
      _requestCancelToken.cancel('controller disposed');
    }
    super.onClose();
  }
}
