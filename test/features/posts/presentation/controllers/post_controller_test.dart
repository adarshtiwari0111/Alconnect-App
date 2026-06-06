import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/features/posts/presentation/controllers/post_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePostService implements IPostService {
  final Map<int, List<Map<String, dynamic>>> pages;

  _FakePostService(this.pages);

  @override
  Future<Response<dynamic>> getPosts(
    int page,
    int limit,
    String? userID, {
    String? search,
    CancelToken? cancelToken,
  }) async {
    return Response<dynamic>(
      requestOptions: RequestOptions(path: '/post/getallposts'),
      statusCode: 200,
      data: {
        'data': pages[page] ?? <Map<String, dynamic>>[],
      },
    );
  }

  @override
  Future<Response<dynamic>> getPostDetails({
    required int postId,
    CancelToken? cancelToken,
  }) async {
    return Response<dynamic>(
      requestOptions: RequestOptions(path: '/post/$postId'),
      statusCode: 200,
      data: {
        'data': _postJson(postId),
      },
    );
  }

  @override
  Future<Response<dynamic>> getPostReactions({
    required int postId,
    CancelToken? cancelToken,
  }) async {
    return Response<dynamic>(
      requestOptions: RequestOptions(path: '/post/$postId/reactions'),
      statusCode: 200,
      data: {
        'data': const <Map<String, dynamic>>[],
      },
    );
  }

  @override
  Future<Response<dynamic>> addPost({
    required String userId,
    required String description,
    required String headline,
    List<String>? postImages,
    List<String>? tags,
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> addOrDeleteReaction({
    required int postId,
    required String reactionType,
    bool remove = false,
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> addComment({
    required int postId,
    required String comment,
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> getPostComments({
    required int postId,
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> updateComment({
    required String commentId,
    required String comment,
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> deleteComment({
    required String commentId,
    CancelToken? cancelToken,
  }) {
    throw UnimplementedError();
  }
}

Map<String, dynamic> _postJson(int id) => {
      'id': id,
      'userId': 'u1',
      'description': 'post-$id',
      'user': {'name': 'Test'},
      'postImages': const <String>[],
      'tags': const <String>[],
    };

void main() {
  group('PostController', () {
    test('fetchAllPosts paginates and sets limit on short page', () async {
      final service = _FakePostService({
        1: List.generate(10, (i) => _postJson(i + 1)),
        2: List.generate(2, (i) => _postJson(i + 11)),
      });
      final controller = PostController(postServices: service);

      await controller.fetchAllPosts();
      expect(controller.allPosts.length, 10);
      expect(controller.isLimit.value, false);

      await controller.fetchAllPosts();
      expect(controller.allPosts.length, 12);
      expect(controller.isLimit.value, true);
    });

    test('refreshPosts resets and reloads from first page', () async {
      final service = _FakePostService({
        1: List.generate(3, (i) => _postJson(i + 1)),
      });
      final controller = PostController(postServices: service);

      await controller.fetchAllPosts();
      expect(controller.allPosts.length, 3);

      await controller.refreshPosts();
      expect(controller.allPosts.length, 3);
      expect(controller.isLimit.value, true);
    });
  });
}
