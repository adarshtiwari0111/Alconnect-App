import 'package:alconnect/core/network/api_client.dart';
import 'package:alconnect/core/network/api_cache_ttls.dart';
import 'package:dio/dio.dart' as dio show CancelToken, Response;
import 'package:alconnect/core/constants/api_constants.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';

/// Post API wrapper for timeline fetch and post creation.
class PostServices implements IPostService {
  final ApiService apiService;

  PostServices({
    required ApiService apiService,
  }) : apiService = apiService;

  @override
  Future<dio.Response<dynamic>> getPosts(int page, int limit, String? userID,
      {String? search, dio.CancelToken? cancelToken}) async {
    final queryParameters = <String, dynamic>{
      "page": page,
      "limit": limit,
      if (userID != null) "userId": userID,
      if (search != null && search.isNotEmpty) "search": search,
    };

    final response = await apiService.get(
      ApiConstants.urlGetAllPosts,
      queryParameters: queryParameters,
      cacheTtl: search != null && search.isNotEmpty
          ? ApiCacheTtls.none
          : ApiCacheTtls.feed,
      cancelToken: cancelToken,
    );

    return response;
  }

  @override
  Future<dio.Response<dynamic>> getPostDetails(
      {required int postId, dio.CancelToken? cancelToken}) async {
    final response = await apiService.get(
      ApiConstants.postDetails(postId),
      cacheTtl: ApiCacheTtls.detail,
      forceRefresh: true,
      cancelToken: cancelToken,
    );

    return response;
  }

  @override
  Future<dio.Response<dynamic>> getPostReactions(
      {required int postId, dio.CancelToken? cancelToken}) async {
    final response = await apiService.get(
      ApiConstants.postReactions(postId),
      cacheTtl: ApiCacheTtls.social,
      forceRefresh: true,
      cancelToken: cancelToken,
    );

    return response;
  }

  /// ➕ Create new post
  @override
  Future<dio.Response<dynamic>> addPost({
    required String userId,
    required String description,
    required String headline,
    List<String>? postImages,
    List<String>? tags,
    dio.CancelToken? cancelToken,
  }) async {
    final response = await apiService.post(
      ApiConstants.urlAddPost,
      {
        "userId": userId,
        "description": description,
        "postImages": postImages ?? [],
        "tags": tags ?? [],
        "headline": headline == "Nill" ? "" : headline,
      },
      cancelToken: cancelToken,
    );

    return response;
  }

  @override
  Future<dio.Response<dynamic>> addOrDeleteReaction({
    required int postId,
    required String reactionType,
    bool remove = false,
    dio.CancelToken? cancelToken,
  }) async {
    final endpoint = ApiConstants.postReaction(postId);

    final response = remove
        ? await apiService.delete(
            endpoint,
            data: {
              "reactionType": reactionType,
            },
            cancelToken: cancelToken,
          )
        : await apiService.post(
            endpoint,
            {
              "reactionType": reactionType,
            },
            cancelToken: cancelToken,
          );

    return response;
  }

  @override
  Future<dio.Response<dynamic>> addComment({
    required int postId,
    required String comment,
    dio.CancelToken? cancelToken,
  }) async {
    final response = await apiService.post(
      ApiConstants.postComment(postId),
      {
        "content": comment,
      },
      cancelToken: cancelToken,
    );

    return response;
  }

  @override
  Future<dio.Response<dynamic>> getPostComments({
    required int postId,
    dio.CancelToken? cancelToken,
  }) async {
    try {
      final response = await apiService.get(
        ApiConstants.postComments(postId),
        cacheTtl: ApiCacheTtls.social,
        forceRefresh: true,
        cancelToken: cancelToken,
      );
      return response;
    } catch (_) {
      final fallbackResponse = await apiService.get(
        ApiConstants.postComment(postId),
        cacheTtl: ApiCacheTtls.social,
        forceRefresh: true,
        cancelToken: cancelToken,
      );
      return fallbackResponse;
    }
  }

  @override
  Future<dio.Response<dynamic>> updateComment({
    required String commentId,
    required String comment,
    dio.CancelToken? cancelToken,
  }) async {
    final response = await apiService.put(
      ApiConstants.postCommentByCommentId(commentId),
      {
        'content': comment,
      },
      cancelToken: cancelToken,
    );
    return response;
  }

  @override
  Future<dio.Response<dynamic>> deleteComment({
    required String commentId,
    dio.CancelToken? cancelToken,
  }) async {
    final response = await apiService.delete(
      ApiConstants.postCommentByCommentId(commentId),
      cancelToken: cancelToken,
    );
    return response;
  }
}
