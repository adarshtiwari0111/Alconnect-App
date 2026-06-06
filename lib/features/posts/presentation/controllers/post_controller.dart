import 'package:alconnect/core/constants/api_pagination.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/network/cancellable_controller.dart';
import 'package:alconnect/core/utils/perf_metrics.dart';
import 'package:alconnect/models/post/post_model.dart';
import 'package:alconnect/services/ChatDatabase.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

enum FeedSyncSource { bootstrap, pullToRefresh, search }

class PostController extends GetxController with CancellableRequests {
  final IPostService _postServices;

  PostController({required IPostService postServices})
      : _postServices = postServices;

  final allPosts = <PostModel>[].obs;
  final selfAllPosts = <PostModel>[].obs;

  final isPaginating = false.obs;
  final selfIsPaginating = false.obs;
  final isLimit = false.obs;
  final selfIsLimit = false.obs;
  final isVisible = true.obs;
  final lastErrorMessage = RxnString();

  /// Current search query driving the feed. Empty string means no filter.
  String _searchQuery = '';

  int _page = ApiPagination.initialPage;
  int selfPage = ApiPagination.initialPage;
  static const int _limit = ApiPagination.defaultPageSize;
  static const int _selfLimit = ApiPagination.defaultPageSize;

  Future<void>? _feedSyncInFlight;
  DateTime? _lastFeedSyncAt;
  static const _feedSyncTtl = Duration(minutes: 5);

  void _logPerf(String message) {
    if (kDebugMode || kProfileMode) {
      debugPrint(message);
    }
  }

  Future<void> fetchUserPosts(String userID, bool refresh) async {
    if (selfIsPaginating.value || (!refresh && selfIsLimit.value)) return;

    try {
      selfIsPaginating.value = true;

      if (refresh) {
        selfPage = 1;
        selfIsLimit.value = false;
        selfAllPosts.clear();
      }

      final response = await _postServices.getPosts(
        selfPage,
        _selfLimit,
        userID,
        cancelToken: requestCancelToken,
      );
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> jsonList = response.data['data'] ?? [];

        final posts = jsonList
            .whereType<Map<String, dynamic>>()
            .map(PostModel.fromApiJson)
            .toList();

        if (posts.length < _selfLimit) {
          selfIsLimit.value = true;
        }

        selfAllPosts.addAll(posts);
        selfPage++;
      }
    } catch (e) {
      if (isCancelledError(e)) return;
      _showError('Something went wrong: $e');
    } finally {
      selfIsPaginating.value = false;
    }
  }

  Future<void> fetchAllPosts({bool refresh = false, String? search}) async {
    if (search != null) {
      _searchQuery = search.trim();
    }

    if (isPaginating.value || isLimit.value) return;

    final stopwatch = Stopwatch()..start();

    try {
      if (refresh) {
        _page = 1;
        isLimit.value = false;
        allPosts.clear();
      }

      isPaginating.value = true;

      final effectiveSearch =
          _searchQuery.isNotEmpty ? _searchQuery : null;

      final cancelToken = effectiveSearch != null
          ? beginOperation('feedSearch')
          : (refresh ? beginOperation('feedRefresh') : requestCancelToken);

      final response = await _postServices.getPosts(
        _page,
        _limit,
        null,
        search: effectiveSearch,
        cancelToken: cancelToken,
      );
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> jsonList = response.data['data'] ?? [];

        final posts = jsonList
            .whereType<Map<String, dynamic>>()
            .map(PostModel.fromApiJson)
            .toList();

        if (posts.length < _limit) {
          isLimit.value = true;
        }

        allPosts.addAll(posts);
        _page++;

        if (_page == 2) {
          ChatDatabase().savePostsPage1(posts).catchError((_) {});
        } else {
          ChatDatabase().appendPosts(posts).catchError((_) {});
        }

        _logPerf(
          '[PERF][POSTS][FETCH] loaded:${posts.length} total:${allPosts.length} page:${_page - 1} in ${stopwatch.elapsedMilliseconds}ms',
        );
        PerfMetrics.record(
          'posts.fetch',
          stopwatch.elapsed,
          context: 'loaded:${posts.length}|total:${allPosts.length}|page:${_page - 1}',
        );
      }
    } catch (e) {
      if (isCancelledError(e)) return;
      _showError('Something went wrong: $e');
      _logPerf(
        '[PERF][POSTS][FETCH_ERROR] in ${stopwatch.elapsedMilliseconds}ms',
      );
      PerfMetrics.record('posts.fetch_error', stopwatch.elapsed);
    } finally {
      isPaginating.value = false;
    }
  }

  void resetPosts({String? search}) {
    allPosts.clear();
    _page = 1;
    isLimit.value = false;
    if (search != null) {
      _searchQuery = search.trim();
    }
  }

  Future<void> refreshPosts({String? search}) async {
    resetPosts(search: search);
    await fetchAllPosts(refresh: true);
  }

  Future<void> loadCachedPostsIfNeeded() async {
    if (allPosts.isNotEmpty) return;

    final cachedPosts = await ChatDatabase().getCachedPosts(limit: 30);
    if (cachedPosts.isNotEmpty) {
      allPosts.addAll(cachedPosts);
      allPosts.refresh();
    }
  }

  bool _shouldRefreshFeed(FeedSyncSource source, bool force) {
    if (force) return true;
    if (allPosts.isEmpty) return true;
    if (source != FeedSyncSource.bootstrap) return true;
    if (_lastFeedSyncAt == null) return true;
    return DateTime.now().difference(_lastFeedSyncAt!) > _feedSyncTtl;
  }

  /// Deduped feed sync for bootstrap and background refresh.
  Future<void> syncFeed({
    required FeedSyncSource source,
    bool force = false,
    bool silent = true,
  }) async {
    if (_feedSyncInFlight != null) {
      return _feedSyncInFlight;
    }

    if (!_shouldRefreshFeed(source, force)) {
      return;
    }

    _feedSyncInFlight = _syncFeedFromApi(silent: silent)
        .whenComplete(() => _feedSyncInFlight = null);

    return _feedSyncInFlight;
  }

  /// Silently fetches page 1 from API and updates DB + in-memory list.
  Future<void> backgroundRefresh() => syncFeed(
        source: FeedSyncSource.bootstrap,
        force: true,
      );

  Future<void> _syncFeedFromApi({required bool silent}) async {
    try {
      if (allPosts.isEmpty) {
        await fetchAllPosts(refresh: true);
        if (allPosts.isNotEmpty) {
          _lastFeedSyncAt = DateTime.now();
        }
        return;
      }

      final response = await _postServices.getPosts(
        1,
        _limit,
        null,
        cancelToken: requestCancelToken,
      );
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> jsonList = response.data['data'] ?? [];
        final posts = jsonList
            .whereType<Map<String, dynamic>>()
            .map(PostModel.fromApiJson)
            .toList();

        if (posts.isEmpty) return;

        await ChatDatabase().savePostsPage1(posts);

        for (final post in posts) {
          final idx = allPosts.indexWhere((p) => p.id == post.id);
          if (idx != -1) {
            allPosts[idx] = post;
          } else {
            allPosts.insert(0, post);
          }
        }
        allPosts.refresh();

        _page = 2;
        isLimit.value = posts.length < _limit;
        _lastFeedSyncAt = DateTime.now();
      }
    } catch (e) {
      if (isCancelledError(e)) return;
      if (!silent || allPosts.isEmpty) {
        _showError('Something went wrong while refreshing posts.');
      }
    }
  }

  Future<PostModel?> fetchPostDetails({required int postId}) async {
    try {
      final response = await _postServices.getPostDetails(
        postId: postId,
        cancelToken: requestCancelToken,
      );
      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300) {
        return null;
      }

      final payload = response.data;
      if (payload is! Map<String, dynamic>) {
        return null;
      }

      final dynamic data = payload['data'] ?? payload['post'] ?? payload;
      if (data is! Map<String, dynamic>) {
        return null;
      }

      final post = PostModel.fromApiJson(data);
      upsertPost(post);
      return post;
    } catch (e) {
      if (isCancelledError(e)) return null;
      _showError('Unable to load post: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchReactionsForPost({
    required int postId,
  }) async {
    try {
      final response = await _postServices.getPostReactions(
        postId: postId,
        cancelToken: requestCancelToken,
      );

      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300) {
        return const [];
      }

      final payload = response.data;
      if (payload is! Map<String, dynamic>) {
        return const [];
      }

      final data = payload['data'];
      final rawList = data is List
          ? data
          : data is Map<String, dynamic>
              ? (data['reactions'] is List ? data['reactions'] as List : const [])
              : const [];

      return rawList
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<bool> reactToPost({
    required int postId,
    required String reactionType,
    bool remove = false,
  }) async {
    try {
      final response = await _postServices.addOrDeleteReaction(
        postId: postId,
        reactionType: reactionType,
        remove: remove,
        cancelToken: requestCancelToken,
      );
      return response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
    } catch (e) {
      _showError('Unable to react to post: $e');
      return false;
    }
  }

  Future<int?> addCommentToPost({
    required int postId,
    required String comment,
    required int currentCommentCount,
  }) async {
    try {
      final response = await _postServices.addComment(
        postId: postId,
        comment: comment,
        cancelToken: requestCancelToken,
      );

      if (response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300) {
        final payload = response.data;
        if (payload is Map<String, dynamic>) {
          final data = payload['data'];
          int? readInt(dynamic source, List<String> keys) {
            if (source is! Map<String, dynamic>) return null;
            for (final key in keys) {
              final value = source[key];
              if (value is int) return value;
              if (value is num) return value.toInt();
            }
            return null;
          }

          final countFromData =
              readInt(data, ['totalComments', 'commentsCount']);
          if (countFromData != null) return countFromData;

          final countFromPayload =
              readInt(payload, ['totalComments', 'commentsCount']);
          if (countFromPayload != null) return countFromPayload;
        }

        return currentCommentCount + 1;
      }
      return null;
    } catch (e) {
      _showError('Unable to add comment: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchCommentsForPost({
    required int postId,
  }) async {
    try {
      final response = await _postServices.getPostComments(
        postId: postId,
        cancelToken: requestCancelToken,
      );

      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300) {
        return const [];
      }

      final payload = response.data;
      if (payload is! Map<String, dynamic>) {
        return const [];
      }

      List<dynamic> rawList = const [];

      final data = payload['data'];
      if (data is List) {
        rawList = data;
      } else if (data is Map<String, dynamic>) {
        final nested =
            data['comments'] ?? data['items'] ?? data['rows'] ?? data['list'];
        if (nested is List) {
          rawList = nested;
        }
      }

      if (rawList.isEmpty) {
        final rootComments = payload['comments'];
        if (rootComments is List) {
          rawList = rootComments;
        }
      }

      return rawList
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> updateCommentOnPost({
    required String commentId,
    required String comment,
  }) async {
    try {
      final response = await _postServices.updateComment(
        commentId: commentId,
        comment: comment,
        cancelToken: requestCancelToken,
      );

      return response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
    } catch (e) {
      _showError('Unable to update comment: $e');
      return false;
    }
  }

  Future<bool> deleteCommentFromPost({
    required String commentId,
  }) async {
    try {
      final response = await _postServices.deleteComment(
        commentId: commentId,
        cancelToken: requestCancelToken,
      );

      return response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
    } catch (e) {
      _showError('Unable to delete comment: $e');
      return false;
    }
  }

  void clearPostsState() {
    allPosts.clear();
    selfAllPosts.clear();
    _page = 1;
    selfPage = 1;
    _searchQuery = '';
    isLimit.value = false;
    selfIsLimit.value = false;
    isVisible.value = true;
    _feedSyncInFlight = null;
    _lastFeedSyncAt = null;
  }

  void upsertPost(PostModel post) {
    void replaceInList(List<PostModel> posts) {
      final index = posts.indexWhere((item) => item.id == post.id);
      if (index == -1) return;
      posts[index] = post;
    }

    replaceInList(allPosts);
    replaceInList(selfAllPosts);
    ChatDatabase().upsertPost(post).catchError((_) {});
  }

  void _showError(String message) {
    lastErrorMessage.value = message;
  }
}