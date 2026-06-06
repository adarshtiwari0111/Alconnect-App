import 'package:alconnect/core/constants/api_pagination.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/features/notifications/data/services/notification_feed_composer.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeConnectionService implements IConnectionService {
  final List<Map<String, dynamic>> requests;

  _FakeConnectionService(this.requests);

  @override
  Future<Response<dynamic>> getRequests({
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    CancelToken? cancelToken,
  }) async {
    return Response<dynamic>(
      requestOptions: RequestOptions(path: '/connection/request'),
      statusCode: 200,
      data: {'data': requests},
    );
  }

  @override
  Future<Response<dynamic>> getSuggestions({
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    String? search,
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> sendRequest(String userId,
      {CancelToken? cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> getSentRequests({
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> updateRequestStatus(
    String requestId,
    String status, {
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> getConnections({
    String? search,
    int page = ApiPagination.initialPage,
    int limit = ApiPagination.defaultPageSize,
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> getProfileNetwork(String userId,
      {CancelToken? cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> sendProfileRequest(String userId,
      {CancelToken? cancelToken}) {
    throw UnimplementedError();
  }
}

void main() {
  test('compose merges requests and dedupes connection notification', () async {
    final composer = NotificationFeedComposer(
      connectionService: _FakeConnectionService([
        {
          'id': 'req-1',
          'status': 'pending',
          'sender': {'id': 'u-2', 'name': 'Alex'},
          'createdAt': DateTime.now().toIso8601String(),
        },
      ]),
    );

    final result = await composer.compose({
      'notifications': [
        {
          'id': 'n-1',
          'type': 'connection_request',
          'payload': {
            'message': 'Alex sent you a connection request',
            'data': {'connectionId': 'req-1'}
          },
          'isRead': false,
          'createdAt': DateTime.now().toIso8601String(),
        },
        {
          'id': 'n-2',
          'type': 'POST_CREATED',
          'payload': {
            'message': 'Sam shared a new post',
            'data': {'authorName': 'Sam'}
          },
          'isRead': true,
          'createdAt': DateTime.now().toIso8601String(),
        },
      ],
    });

    expect(result.pendingRequests.length, 1);
    expect(result.notifications.length, 2);
    expect(result.unreadCount, 1);
  });
}
