import 'package:alconnect/core/constants/api_pagination.dart';
import 'dart:async';

import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/network/cancellable_controller.dart';
import 'package:alconnect/features/jobs/data/services/JobServices.dart';
import 'package:alconnect/models/BusinessModel.dart';
import 'package:alconnect/models/JobModel.dart';
import 'package:alconnect/features/connections/presentation/controllers/connection_controller.dart';
import 'package:get/get.dart';

/// Unified explore screen state manager.
///
/// Owns data for Jobs and Business tabs. People/suggestions live in
/// [ConnectionController] as the single source of truth.
class ExploreController extends GetxController with CancellableRequests {
  final JobServices _jobServices;
  final IBusinessService _businessService;

  ExploreController({
    required JobServices jobServices,
    required IBusinessService businessService,
  })  : _jobServices = jobServices,
        _businessService = businessService;

  ConnectionController get _connections => Get.find<ConnectionController>();

  // ── Jobs tab ──────────────────────────────────────────────────────────────

  final jobs = <Job>[].obs;
  final isJobsLoading = false.obs;
  final isJobsPaginating = false.obs;
  final hasMoreJobs = true.obs;
  final jobsSortLatest = true.obs;

  int _jobsPage = ApiPagination.initialPage;
  static const _jobsLimit = ApiPagination.defaultPageSize;

  /// Tracks job IDs that have an in-flight apply request.
  final applyingJobIds = <String>[].obs;

  /// Tracks job IDs the current user has already applied to (session-local).
  final appliedJobIds = <String>[].obs;

  // ── Business tab ──────────────────────────────────────────────────────────

  final businesses = <BusinessModel>[].obs;
  final isBusinessLoading = false.obs;
  final selectedIndustry = RxnString();
  final selectedDomain = RxnString();
  final selectedStage = RxnString();
  /// `mine` = own businesses, `others` = not owned by current user (default)
  final businessOwnershipFilter = RxString('others');

  bool get hasBusinessFilters =>
      (selectedIndustry.value ?? '').isNotEmpty ||
      (selectedDomain.value ?? '').isNotEmpty ||
      (selectedStage.value ?? '').isNotEmpty ||
      businessOwnershipFilter.value == 'mine';

  // ── Shared ────────────────────────────────────────────────────────────────

  final searchQuery = ''.obs;
  final selectedTab = 0.obs;

  @override
  void onInit() {
    super.onInit();
    unawaited(Future.wait([
      loadSuggestions(),
      loadJobs(),
      loadBusinesses(),
    ]));
  }

  // ── People (delegated to ConnectionController) ────────────────────────────

  Future<void> loadSuggestions({bool forceRefresh = false}) async {
    await _connections.fetchSuggestions(
      search: searchQuery.value.trim().isEmpty ? null : searchQuery.value.trim(),
      forceRefresh: forceRefresh,
    );
  }

  Future<void> sendConnectionRequest(String userId) async {
    await _connections.sendConnectionRequest(userId);
  }

  // ── Jobs ──────────────────────────────────────────────────────────────────

  List<dynamic> _extractJobList(dynamic data) {
    if (data is List) return data;
    if (data is! Map) return <dynamic>[];

    final map = Map<String, dynamic>.from(data);
    final inner = map['data'];
    if (inner is List) return inner;
    if (inner is Map) {
      final nested = Map<String, dynamic>.from(inner);
      if (nested['jobs'] is List) return nested['jobs'] as List;
    }
    if (map['jobs'] is List) return map['jobs'] as List;
    return <dynamic>[];
  }

  int _parseJobsTotal(dynamic data) {
    if (data is! Map) return 0;
    final map = Map<String, dynamic>.from(data);
    final inner = map['data'];
    if (inner is Map) {
      final total = inner['total'];
      if (total is num) return total.toInt();
    }
    final total = map['total'];
    if (total is num) return total.toInt();
    return 0;
  }

  Future<void> loadJobs({bool forceRefresh = false, bool loadMore = false}) async {
    if (loadMore) {
      if (isJobsPaginating.value || !hasMoreJobs.value || isJobsLoading.value) {
        return;
      }
      isJobsPaginating.value = true;
    } else {
      if (isJobsLoading.value && !forceRefresh) return;
      isJobsLoading.value = true;
      _jobsPage = ApiPagination.initialPage;
      hasMoreJobs.value = true;
    }

    try {
      final search = searchQuery.value.trim().isEmpty
          ? null
          : searchQuery.value.trim();
      final cancelToken = loadMore
          ? requestCancelToken
          : beginOperation('jobsSearch');
      final response = await _jobServices.getAllJobs(
        page: _jobsPage,
        limit: _jobsLimit,
        search: search,
        cancelToken: cancelToken,
      );
      if (response != null && response.statusCode == 200) {
        final list = _extractJobList(response.data);
        var parsed = list
            .whereType<Map<String, dynamic>>()
            .map(Job.fromJson)
            .toList();
        parsed.sort((a, b) => jobsSortLatest.value
            ? b.createdAt.compareTo(a.createdAt)
            : a.createdAt.compareTo(b.createdAt));

        if (loadMore) {
          final existingIds = jobs.map((job) => job.id).toSet();
          jobs.addAll(
            parsed.where((job) => !existingIds.contains(job.id)),
          );
        } else {
          jobs.value = parsed;
        }

        final total = _parseJobsTotal(response.data);
        if (total > 0) {
          hasMoreJobs.value = jobs.length < total;
        } else {
          hasMoreJobs.value = parsed.length >= _jobsLimit;
        }

        if (parsed.isNotEmpty) {
          _jobsPage++;
        } else {
          hasMoreJobs.value = false;
        }
      }
    } catch (e) {
      if (isCancelledError(e)) return;
    } finally {
      isJobsLoading.value = false;
      isJobsPaginating.value = false;
    }
  }

  void toggleJobSort() {
    jobsSortLatest.value = !jobsSortLatest.value;
    final sorted = [...jobs];
    sorted.sort((a, b) => jobsSortLatest.value
        ? b.createdAt.compareTo(a.createdAt)
        : a.createdAt.compareTo(b.createdAt));
    jobs.value = sorted;
  }

  bool isJobOwnedByCurrentUser(Job job, String? currentUserId) {
    if (currentUserId == null || currentUserId.isEmpty) return false;
    return job.isOwnedBy(currentUserId);
  }

  Future<void> applyToJob(String jobId, {String? currentUserId}) async {
    if (applyingJobIds.contains(jobId)) return;
    if (appliedJobIds.contains(jobId)) return;

    final owned = jobs.any(
      (j) => j.id == jobId && isJobOwnedByCurrentUser(j, currentUserId),
    );
    if (owned) return;

    applyingJobIds.add(jobId);
    try {
      final response = await _jobServices.applyToJob(
        jobId,
        cancelToken: requestCancelToken,
      );
      final success =
          response != null && (response.statusCode == 200 || response.statusCode == 201);
      if (success) {
        appliedJobIds.add(jobId);
        Get.snackbar(
          'Applied!',
          'Your application has been submitted.',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      }
    } catch (e) {
      if (isCancelledError(e)) return;
    } finally {
      applyingJobIds.remove(jobId);
    }
  }

  // ── Business ──────────────────────────────────────────────────────────────

  List<dynamic> _extractBusinessList(dynamic data) {
    if (data is List) return data;
    if (data is! Map) return <dynamic>[];

    final map = Map<String, dynamic>.from(data);
    final inner = map['data'];
    if (inner is List) return inner;
    if (inner is Map) {
      final nested = Map<String, dynamic>.from(inner);
      if (nested['businesses'] is List) return nested['businesses'] as List;
    }
    if (map['businesses'] is List) return map['businesses'] as List;
    return <dynamic>[];
  }

  Future<void> loadBusinesses({bool forceRefresh = false}) async {
    if (isBusinessLoading.value && !forceRefresh) return;
    isBusinessLoading.value = true;
    try {
      final cancelToken = beginOperation('businessSearch');
      final response = await _businessService.getAllBusinesses(
        1,
        20,
        search: searchQuery.value.trim().isEmpty ? null : searchQuery.value.trim(),
        industry: selectedIndustry.value,
        domain: selectedDomain.value,
        stage: selectedStage.value,
        ownership: businessOwnershipFilter.value,
        cancelToken: cancelToken,
      );
      if (response != null && response.statusCode == 200) {
        final list = _extractBusinessList(response.data);
        businesses.value = list
            .whereType<Map<String, dynamic>>()
            .map(BusinessModel.fromJson)
            .toList();
      }
    } catch (e) {
      if (isCancelledError(e)) return;
    } finally {
      isBusinessLoading.value = false;
    }
  }

  void setBusinessIndustry(String? value) {
    selectedIndustry.value = value?.trim().isEmpty == true ? null : value?.trim();
    selectedDomain.value = null;
    loadBusinesses(forceRefresh: true);
  }

  void setBusinessDomain(String? value) {
    selectedDomain.value = value?.trim().isEmpty == true ? null : value?.trim();
    loadBusinesses(forceRefresh: true);
  }

  void setBusinessStage(String? value) {
    selectedStage.value = value?.trim().isEmpty == true ? null : value?.trim();
    loadBusinesses(forceRefresh: true);
  }

  void setBusinessOwnershipFilter(String value) {
    final normalized = value == 'mine' ? 'mine' : 'others';
    if (businessOwnershipFilter.value == normalized) return;
    businessOwnershipFilter.value = normalized;
    loadBusinesses(forceRefresh: true);
  }

  void clearBusinessFilters() {
    selectedIndustry.value = null;
    selectedDomain.value = null;
    selectedStage.value = null;
    businessOwnershipFilter.value = 'others';
    loadBusinesses(forceRefresh: true);
  }

  // ── Search ────────────────────────────────────────────────────────────────

  void onSearchChanged(String query) {
    searchQuery.value = query;
    if (selectedTab.value == 0) {
      loadSuggestions(forceRefresh: true);
    } else if (selectedTab.value == 1) {
      loadJobs(forceRefresh: true);
    } else if (selectedTab.value == 2) {
      loadBusinesses(forceRefresh: true);
    }
  }
}
