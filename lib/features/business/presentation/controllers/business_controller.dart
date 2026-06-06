import 'package:alconnect/models/BusinessModel.dart';
import 'package:alconnect/models/ChatModel.dart';
import 'package:alconnect/core/contracts/service_contracts.dart';
import 'package:alconnect/core/network/cancellable_controller.dart';
// import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Manages business module state including discovery, ownership,
/// collaboration requests, and business details.
class BusinessController extends GetxController with CancellableRequests {
  final IBusinessService _service;

  BusinessController({required IBusinessService service})
      : _service = service;

  // ===========================
  // Observable State
  // ===========================

  final allBusinesses = <BusinessModel>[].obs;
  final myBusinesses = <BusinessModel>[].obs;
  final collaboratingBusinesses = <BusinessModel>[].obs;
  final collaborationRequests = <CollaborationRequestModel>[].obs;
  final businessInterests = <BusinessInterestModel>[].obs;
  final interestSummary = <String, int>{}.obs;
  final mySentInterests = <String, List<String>>{}.obs;

  final selectedBusiness = Rxn<BusinessModel>();
  final lastErrorMessage = RxnString();
  final lastSuccessMessage = RxnString();

  final isLoading = false.obs;
  final isPaginating = false.obs;
  final isLimit = false.obs;
  final startingChatForUserId = RxnString();

  int _page = 1;
  final int _limit = 10;

  // ===========================
  // Pagination: Discover
  // ===========================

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

  Future<void> fetchAllBusinesses({bool refresh = false}) async {
    if (isPaginating.value || isLimit.value) return;

    try {
      if (refresh) {
        _page = 1;
        isLimit.value = false;
        allBusinesses.clear();
      }

      isPaginating.value = true;

      final response =
          await _service.getAllBusinesses(_page, _limit, cancelToken: requestCancelToken);

      if (response?.statusCode == 200) {
        final jsonList = _extractBusinessList(response!.data);

        final businesses =
            jsonList.map((e) => BusinessModel.fromJson(e)).toList();

        if (businesses.length < _limit) {
          isLimit.value = true;
        }

        allBusinesses.addAll(businesses);
        _page++;
      } else {
        _showError("Failed to load businesses");
      }
    } catch (e) {
      if (isCancelledError(e)) return;
      _showError("Something went wrong");
    } finally {
      isPaginating.value = false;
    }
  }

  // ===========================
  // My Businesses
  // ===========================

  Future<void> fetchMyBusinesses() async {
    try {
      isLoading.value = true;

      final response =
          await _service.getMyBusinesses(cancelToken: requestCancelToken);

      if (response?.statusCode == 200 && response?.data?['data'] != null) {
        final List<dynamic> jsonList = response!.data['data'];

        myBusinesses.value =
            jsonList.map((e) => BusinessModel.fromJson(e)).toList();
      } else {
        _showError("Failed to load your businesses");
      }
    } catch (e) {
      if (isCancelledError(e)) return;
      _showError("Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // Collaborating
  // ===========================

  Future<void> fetchCollaboratingBusinesses() async {
    try {
      isLoading.value = true;

      final response = await _service.getCollaboratingBusinesses(
        cancelToken: requestCancelToken,
      );

      if (response?.statusCode == 200 && response?.data?['data'] != null) {
        final List<dynamic> jsonList = response!.data['data'];

        collaboratingBusinesses.value =
            jsonList.map((e) => BusinessModel.fromJson(e)).toList();
      } else {
        _showError("Failed to load collaborations");
      }
    } catch (_) {
      _showError("Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // Create
  // ===========================

  Future<bool> createBusiness(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;

      final response =
          await _service.createBusiness(data, cancelToken: requestCancelToken);

      if (response?.statusCode == 201) {
        await fetchMyBusinesses();
        return true;
      }

      _showError("Failed to create business");
      return false;
    } catch (_) {
      _showError("Something went wrong");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // Update
  // ===========================

  Future<bool> updateBusiness(String id, Map<String, dynamic> data) async {
    try {
      isLoading.value = true;

      final response = await _service.updateBusiness(
        id,
        data,
        cancelToken: requestCancelToken,
      );

      if (response?.statusCode == 200) {
        await fetchMyBusinesses();
        return true;
      }

      _showError("Failed to update business");
      return false;
    } catch (_) {
      _showError("Something went wrong");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // Delete
  // ===========================

  Future<bool> deleteBusiness(String id) async {
    try {
      isLoading.value = true;

      final response =
          await _service.deleteBusiness(id, cancelToken: requestCancelToken);

      if (response?.statusCode == 200) {
        myBusinesses.removeWhere((b) => b.id == id);
        return true;
      }

      _showError("Failed to delete business");
      return false;
    } catch (_) {
      _showError("Something went wrong");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // Show Interest
  // ===========================

  String _extractErrorMessage(dynamic response, String fallback) {
    final data = response?.data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final message = map['message'] ?? map['error'];
      if (message != null && message.toString().isNotEmpty) {
        return message.toString();
      }
    }
    return fallback;
  }

  List<String> sentInterestsFor(String businessId) {
    return mySentInterests[businessId] ?? const [];
  }

  Future<List<String>> loadMyInterestsForBusiness(String businessId) async {
    try {
      final response = await _service.getMyInterestsForBusiness(
        businessId,
        cancelToken: requestCancelToken,
      );

      if (response?.statusCode == 200 && response?.data?['data'] != null) {
        final data = Map<String, dynamic>.from(response!.data['data']);
        final types = (data['interestTypes'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            <String>[];
        mySentInterests[businessId] = types;
        mySentInterests.refresh();
        return types;
      }
    } catch (_) {
      // Ignore — sheet can still allow sending interest.
    }
    return sentInterestsFor(businessId);
  }

  Future<bool> showInterest(
    String businessId,
    String interestType, {
    String message = '',
  }) async {
    try {
      final response = await _service.showInterest(
        businessId,
        interestType,
        message: message,
        cancelToken: requestCancelToken,
      );

      if (response?.statusCode == 201) {
        final existing = List<String>.from(sentInterestsFor(businessId));
        if (!existing.contains(interestType)) {
          existing.add(interestType);
          mySentInterests[businessId] = existing;
          mySentInterests.refresh();
        }
        lastSuccessMessage.value = 'Interest sent successfully';
        return true;
      }

      if (response?.statusCode == 409) {
        _showError('You have already shown interest for this option');
        await loadMyInterestsForBusiness(businessId);
        return false;
      }

      _showError(_extractErrorMessage(response, 'Failed to send interest'));
      return false;
    } catch (_) {
      _showError('Something went wrong');
      return false;
    }
  }

  Future<void> fetchBusinessInterests(String businessId) async {
    try {
      isLoading.value = true;

      final response = await _service.getBusinessInterests(
        businessId,
        cancelToken: requestCancelToken,
      );

      if (response?.statusCode == 200 && response?.data?['data'] != null) {
        final data = Map<String, dynamic>.from(response!.data['data']);
        final jsonList = data['interests'] as List? ?? [];

        businessInterests.value = jsonList
            .map((e) => BusinessInterestModel.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ))
            .toList();

        final summaryList = data['summary'] as List? ?? [];
        interestSummary.value = {
          for (final item in summaryList)
            if (item is Map)
              item['interestType']?.toString() ?? '': (item['count'] as num?)?.toInt() ?? 0,
        };
      } else {
        _showError(_extractErrorMessage(response, 'Failed to load interests'));
      }
    } catch (_) {
      _showError('Something went wrong');
    } finally {
      isLoading.value = false;
    }
  }

  Future<ChatModel?> startChatFromInterest(
    String businessId,
    String participantUserId,
  ) async {
    final participantId = participantUserId.trim();
    if (participantId.isEmpty) return null;
    if (startingChatForUserId.value == participantId) return null;

    startingChatForUserId.value = participantId;
    try {
      final response = await _service.startChatFromBusinessInterest(
        businessId,
        participantId,
        cancelToken: requestCancelToken,
      );

      if (response?.statusCode == 200 && response?.data != null) {
        final body = response!.data;
        final raw = body is Map ? (body['data'] ?? body) : null;
        if (raw is Map) {
          final tokenService = Get.find<ITokenService>();
          final userId = await tokenService.getUserId();
          if (userId != null) {
            return ChatModel.fromJson(
              Map<String, dynamic>.from(raw),
              userId,
            );
          }
        }
      }

      _showError(_extractErrorMessage(response, 'Could not start chat'));
      return null;
    } catch (_) {
      _showError('Something went wrong');
      return null;
    } finally {
      startingChatForUserId.value = null;
    }
  }

  // ===========================
  // Collaboration Request
  // ===========================

  Future<bool> requestCollaboration(String businessId, String message) async {
    try {
      isLoading.value = true;

      final response = await _service.requestCollaboration(
        businessId,
        message,
        cancelToken: requestCancelToken,
      );

      return response?.statusCode == 201;
    } catch (_) {
      _showError("Failed to send request");
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // Fetch Requests
  // ===========================

  Future<void> fetchCollaborationRequests(String businessId) async {
    try {
      isLoading.value = true;

      final response = await _service.getCollaborationRequests(
        businessId,
        cancelToken: requestCancelToken,
      );

      if (response?.statusCode == 200 && response?.data?['data'] != null) {
        final List<dynamic> jsonList = response!.data['data'];

        collaborationRequests.value =
            jsonList.map((e) => CollaborationRequestModel.fromJson(e)).toList();
      } else {
        _showError("Failed to load requests");
      }
    } catch (_) {
      _showError("Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }

  // ===========================
  // Details
  // ===========================

  Future<void> getBusinessDetails(String id) async {
    try {
      isLoading.value = true;

      final response =
          await _service.getBusinessById(id, cancelToken: requestCancelToken);

      if (response?.statusCode == 200 && response?.data?['data'] != null) {
        selectedBusiness.value = BusinessModel.fromJson(response!.data['data']);
      } else {
        _showError("Failed to load details");
      }
    } catch (_) {
      _showError("Something went wrong");
    } finally {
      isLoading.value = false;
    }
  }

  /// Records a detail-page view and refreshes the displayed view count.
  Future<void> recordBusinessView(String id) async {
    try {
      final response =
          await _service.recordBusinessView(id, cancelToken: requestCancelToken);
      if (response?.statusCode != 200) return;

      final body = response?.data;
      final data = body is Map ? body['data'] : null;
      if (data is! Map) return;

      final count = data['viewCount'];
      if (count is! num) return;

      final business = selectedBusiness.value;
      if (business != null && business.id == id) {
        selectedBusiness.value =
            business.copyWith(viewCount: count.toInt());
      }
    } catch (_) {
      // View tracking should not block the details screen.
    }
  }

  // ===========================
  // Common Error Handler
  // ===========================

  void _showError(String message) {
    lastErrorMessage.value = message;
  }

  // ===========================
// Update Collaboration Request Status
// ===========================

  Future<bool> updateCollaborationRequestStatus(
    String businessId,
    String requestId,
    String status, // 'accepted' | 'rejected'
  ) async {
    try {
      isLoading.value = true;

      final response = await _service.updateCollaborationRequestStatus(
        businessId,
        requestId,
        status,
        cancelToken: requestCancelToken,
      );

      if (response?.statusCode == 200) {
        // Remove updated request from list
        collaborationRequests.removeWhere((r) => r.id == requestId);

        // If accepted → refresh business data
        if (status == 'accepted') {
          await fetchCollaborationRequests(businessId);
          await getBusinessDetails(businessId);
        }

        lastSuccessMessage.value =
            'Request ${status == 'accepted' ? 'accepted' : 'rejected'}';

        return true;
      }

      _showError("Failed to update request");
      return false;
    } catch (e) {
      _showError("Something went wrong");
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
