import 'dart:async';

import 'package:alconnect/core/constants/api_pagination.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/network/cancellable_controller.dart';
import 'package:alconnect/models/connection/connection_models.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// Connection domain state manager.
///
/// This controller caches fetched datasets to prevent redundant network calls
/// when users move between tabs. Use `forceRefresh: true` (or the dedicated
/// refresh helpers) to explicitly reload from server.
class ConnectionController extends GetxController with CancellableRequests {
  final IConnectionService _service;

  ConnectionController({required IConnectionService service})
      : _service = service;

  bool _hasLoadedSuggestions = false;
  bool _hasLoadedConnections = false;
  bool _hasLoadedRequests = false;
  bool _hasLoadedSentRequests = false;

  final suggestions = <ConnectionUserModel>[].obs;
  final suggestionsTotalCount = 0.obs;
  final suggestionsCurrentPage = ApiPagination.initialPage.obs;
  final suggestionsPageLimit = ApiPagination.defaultPageSize.obs;
  final hasMoreSuggestions = false.obs;

  final connections = <ConnectionUserModel>[].obs;
  final conRequests = <ConnectionRequestModel>[].obs;
  final sentRequests = <ConnectionRequestModel>[].obs;

  final isLoadingSuggestions = false.obs;
  final isLoadingConnections = false.obs;
  final isLoadingRequests = false.obs;
  final sendingRequestIds = <String>[].obs;
  final updatingRequestIds = <String>[].obs;
  final lastErrorMessage = RxnString();
  final lastSuccessMessage = RxnString();

  /// Safely extracts a list payload from multiple backend response shapes.
  List<dynamic> _extractList(dynamic data,
      {List<String> keys = const [
        'data',
        'items',
        'notifications',
        'requests',
        'connections',
        'users',
      ]}) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final key in keys) {
        final value = data[key];
        if (value is List) return value;
      }
      final nestedData = data['data'];
      if (nestedData is Map<String, dynamic>) {
        for (final key in keys) {
          final value = nestedData[key];
          if (value is List) return value;
        }
      }
    }
    return const [];
  }

  Future<void> fetchSuggestions({
    String? search,
    bool loadMore = false,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    // Search queries should always hit server for fresh filtered results.
    final hasSearch = search != null && search.trim().isNotEmpty;

    if (!forceRefresh && !loadMore && !hasSearch && _hasLoadedSuggestions) {
      return;
    }

    if (loadMore && !hasMoreSuggestions.value) return;
    try {
      isLoadingSuggestions.value = true;
      final page = loadMore ? suggestionsCurrentPage.value + 1 : 1;
      final token = cancelToken ??
          (hasSearch
              ? beginOperation('connectionSearch')
              : requestCancelToken);
      final response = await _service.getSuggestions(
        search: search,
        page: page,
        limit: suggestionsPageLimit.value,
        cancelToken: token,
      );

      // Handle both { users, total, page, limit } and { data: { users, total, page, limit } }
      final raw = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};
      final inner = raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;

      final usersList = inner['users'];
      final jsonList = usersList is List ? usersList : <dynamic>[];
      final total = inner['total'] is num ? (inner['total'] as num).toInt() : 0;
      final returnedPage =
          inner['page'] is num ? (inner['page'] as num).toInt() : page;

      final parsed = jsonList
          .whereType<Map<String, dynamic>>()
          .map(ConnectionUserModel.fromJson)
          .toList();

      if (loadMore) {
        suggestions.addAll(parsed);
      } else {
        suggestions.value = parsed;
      }

      suggestionsTotalCount.value = total;
      suggestionsCurrentPage.value = returnedPage;
      hasMoreSuggestions.value = suggestions.length < total;

      if (!hasSearch) {
        _hasLoadedSuggestions = true;
      }
    } catch (e) {
      if (isCancelledError(e)) return;
      _showError('Failed to load suggestions');
    } finally {
      isLoadingSuggestions.value = false;
    }
  }

  Future<void> fetchConnections({
    String? search,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    // Search queries should always hit server for fresh filtered results.
    final hasSearch = search != null && search.trim().isNotEmpty;

    if (!forceRefresh && !hasSearch && _hasLoadedConnections) {
      return;
    }

    try {
      isLoadingConnections.value = true;
      final token = cancelToken ??
          (hasSearch
              ? beginOperation('connectionSearch')
              : requestCancelToken);
      final response = await _service.getConnections(
        search: search,
        page: ApiPagination.initialPage,
        limit: ApiPagination.defaultPageSize,
        cancelToken: token,
      );
      // Backend returns: data: [{ id, status, user: {id, name, photoURL, ...}, connectedUser: {...} }]
      final jsonList = _extractList(
        response.data,
        keys: const ['connections', 'data'],
      );
      connections.value = jsonList
          .whereType<Map<String, dynamic>>()
          .map(ConnectionUserModel.fromConnectionRecord)
          .toList();

      if (!hasSearch) {
        _hasLoadedConnections = true;
      }
    } catch (e) {
      if (isCancelledError(e)) return;
      _showError('Failed to load connections');
    } finally {
      isLoadingConnections.value = false;
    }
  }

  Future<void> fetchRequests({
    bool forceRefresh = false,
    bool manageLoadingState = true,
  }) async {
    if (!forceRefresh && _hasLoadedRequests) {
      return;
    }

    try {
      if (manageLoadingState) isLoadingRequests.value = true;
      final response = await _service.getRequests(
        page: ApiPagination.initialPage,
        limit: ApiPagination.defaultPageSize,
        cancelToken: requestCancelToken,
      );
      final jsonList = _extractList(
        response.data,
        keys: const ['requests', 'data', 'invitations', 'items'],
      );
      conRequests.value = jsonList
          .whereType<Map<String, dynamic>>()
          .map(ConnectionRequestModel.fromJson)
          .toList();
      _hasLoadedRequests = true;
    } catch (e) {
      if (isCancelledError(e)) return;
      _showError('Failed to load requests');
    } finally {
      if (manageLoadingState) isLoadingRequests.value = false;
    }
  }

  Future<void> fetchSentRequests({
    bool forceRefresh = false,
    bool manageLoadingState = true,
  }) async {
    if (!forceRefresh && _hasLoadedSentRequests) {
      return;
    }

    try {
      if (manageLoadingState) isLoadingRequests.value = true;
      final response = await _service.getSentRequests(
        page: ApiPagination.initialPage,
        limit: ApiPagination.defaultPageSize,
        cancelToken: requestCancelToken,
      );
      final jsonList = _extractList(
        response.data,
        keys: const ['requests', 'sent', 'data', 'items'],
      );
      sentRequests.value = jsonList
          .whereType<Map<String, dynamic>>()
          .map(ConnectionRequestModel.fromJson)
          .toList();
      _hasLoadedSentRequests = true;
    } catch (e) {
      if (isCancelledError(e)) return;
      _showError('Failed to load sent requests');
    } finally {
      if (manageLoadingState) isLoadingRequests.value = false;
    }
  }

  Future<void> _loadRequestsInParallel({
    bool forceRefresh = false,
  }) async {
    isLoadingRequests.value = true;
    try {
      await Future.wait([
        fetchRequests(forceRefresh: forceRefresh, manageLoadingState: false),
        fetchSentRequests(forceRefresh: forceRefresh, manageLoadingState: false),
      ]);
    } finally {
      isLoadingRequests.value = false;
    }
  }

  Future<void> ensureInitialConnectionsLoaded({String? search}) async {
    final hasSearch = search != null && search.trim().isNotEmpty;
    final searchToken = hasSearch ? beginOperation('connectionSearch') : null;
    await Future.wait([
      _loadRequestsInParallel(),
      fetchConnections(search: search, cancelToken: searchToken),
      fetchSuggestions(search: search, cancelToken: searchToken),
    ]);
  }

  Future<void> refreshConnections({String? search}) async {
    final hasSearch = search != null && search.trim().isNotEmpty;
    final searchToken = hasSearch ? beginOperation('connectionSearch') : null;
    await Future.wait([
      _loadRequestsInParallel(forceRefresh: true),
      fetchConnections(
        search: search,
        forceRefresh: true,
        cancelToken: searchToken,
      ),
      fetchSuggestions(
        search: search,
        forceRefresh: true,
        cancelToken: searchToken,
      ),
    ]);
  }

  Future<void> searchConnections(String search) async {
    final token = beginOperation('connectionSearch');
    await Future.wait([
      fetchConnections(
        search: search,
        forceRefresh: true,
        cancelToken: token,
      ),
      fetchSuggestions(
        search: search,
        forceRefresh: true,
        cancelToken: token,
      ),
    ]);
  }

  Future<void> ensureRequestsLoaded() async {
    await _loadRequestsInParallel();
  }

  Future<void> _syncAfterSendRequest() async {
    await _loadRequestsInParallel(forceRefresh: true);
  }

  /// Locally removes a suggestion card without a network call (client-side dismiss).
  void dismissSuggestion(String userId) {
    suggestions.removeWhere((user) => user.id == userId);
  }

  Future<bool> sendConnectionRequest(String userId) async {
    final normalizedUserId = userId.trim();
    if (normalizedUserId.isEmpty) {
      _showError('Invalid user id');
      return false;
    }
    if (sendingRequestIds.contains(normalizedUserId)) return false;

    try {
      sendingRequestIds.add(normalizedUserId);
      final response = await _service.sendRequest(
        normalizedUserId,
        cancelToken: requestCancelToken,
      );
      final success = response.statusCode == 200 || response.statusCode == 201;

      if (success) {
        final index =
            suggestions.indexWhere((user) => user.id == normalizedUserId);
        if (index != -1) {
          final user = suggestions[index];
          suggestions[index] = ConnectionUserModel(
            id: user.id,
            name: user.name,
            photoUrl: user.photoUrl,
            coverImageUrl: user.coverImageUrl,
            headline: user.headline,
            designation: user.designation,
            company: user.company,
            mutualConnections: user.mutualConnections,
            connectionStatus: ConnectionStatus.pending,
            city: user.city,
            state: user.state,
            country: user.country,
            department: user.department,
            batch: user.batch,
            skills: user.skills,
            isVerified: user.isVerified,
          );
        }
        unawaited(_syncAfterSendRequest());
        lastSuccessMessage.value = 'Connection request sent';
      }

      return success;
    } catch (e) {
      if (isCancelledError(e)) return false;
      _showError('Failed to send request');
      return false;
    } finally {
      sendingRequestIds.remove(normalizedUserId);
    }
  }

  String _normalizeRequestStatus(String status) {
    switch (status.toLowerCase()) {
      case 'decline':
      case 'declined':
      case 'reject':
      case 'rejected':
        return 'reject';
      case 'accepted':
        return 'accept';
      case 'withdraw':
      case 'cancel':
      case 'cancelled':
        return 'cancel';
      default:
        return status.toLowerCase();
    }
  }

  Future<bool> respondToRequest(String requestId, String status) async {
    if (updatingRequestIds.contains(requestId)) return false;

    final normalized = _normalizeRequestStatus(status);

    try {
      updatingRequestIds.add(requestId);
      final response = await _service.updateRequestStatus(
        requestId,
        normalized,
        cancelToken: requestCancelToken,
      );
      final success = response.statusCode == 200 || response.statusCode == 204;

      if (success) {
        conRequests.removeWhere((request) => request.id == requestId);
        sentRequests.removeWhere((request) => request.id == requestId);
        await Future.wait([
          fetchConnections(forceRefresh: true),
          fetchSuggestions(forceRefresh: true),
          fetchSentRequests(forceRefresh: true, manageLoadingState: false),
        ]);
        lastSuccessMessage.value = switch (normalized) {
          'accept' => 'Connection request accepted',
          'cancel' => 'Connection request withdrawn',
          _ => 'Connection request declined',
        };
      }

      return success;
    } catch (e) {
      if (isCancelledError(e)) return false;
      _showError('Failed to update request');
      return false;
    } finally {
      updatingRequestIds.remove(requestId);
    }
  }

  Future<bool> withdrawRequest(String requestId) =>
      respondToRequest(requestId, 'cancel');

  Future<void> refreshAll({String? search}) async {
    await refreshConnections(search: search);
  }

  void _showError(String message) {
    lastErrorMessage.value = message;
  }
}
