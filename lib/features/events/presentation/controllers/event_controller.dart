import 'dart:async';

import 'package:alconnect/core/network/cancellable_controller.dart';
import 'package:alconnect/features/events/data/services/event_services.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/models/event/event_category_model.dart';
import 'package:alconnect/models/event/event_model.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

class EventController extends GetxController with CancellableRequests {
  EventController({required EventServices eventServices})
      : _services = eventServices;

  final EventServices _services;

  final allEvents = <EventModel>[].obs;
  final myEvents = <EventModel>[].obs;
  final categories = <EventCategory>[].obs;
  final selectedEvent = Rxn<EventModel>();
  final registeredIds = <int>{}.obs;

  final isLoading = false.obs;
  final isPaginating = false.obs;
  final isLimit = false.obs;
  final isCategoryLoading = false.obs;
  final lastError = RxnString();
  final myEventsLoaded = false.obs;

  int _page = 1;
  static const _limit = 10;
  CancelToken? _activeFeedToken;

  @override
  void onInit() {
    super.onInit();
    categories.assignAll(defaultEventCategories);
    unawaited(Future.wait([
      fetchCategories(),
      fetchMyEvents(),
      fetchAllEvents(refresh: true),
    ]));
  }

  Future<void> fetchCategories() async {
    isCategoryLoading.value = true;
    try {
      final res = await _services.getCategories(cancelToken: requestCancelToken);
      if (res?.statusCode == 200) {
        final parsed = _parseCategories(res!.data);
        if (parsed.isNotEmpty) {
          categories.assignAll(parsed);
          return;
        }
      } else if (kDebugMode) {
        debugPrint(
          '[EventController] fetchCategories failed: '
          'status=${res?.statusCode}',
        );
      }
      categories.assignAll(defaultEventCategories);
    } catch (e) {
      if (isCancelledError(e)) return;
      if (kDebugMode) debugPrint('[EventController] fetchCategories: $e');
      categories.assignAll(defaultEventCategories);
    } finally {
      isCategoryLoading.value = false;
    }
  }

  List<EventCategory> _parseCategories(dynamic data) {
    final list = _extractList(data);
    final parsed = <EventCategory>[];
    for (final item in list) {
      if (item is! Map) continue;
      try {
        parsed.add(
          EventCategory.fromJson(Map<String, dynamic>.from(item)),
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[EventController] category item parse failed: $e');
        }
      }
    }
    return parsed;
  }

  List<dynamic> _extractList(dynamic data) {
    if (data is List) return data;
    if (data is! Map) return const [];

    final map = Map<String, dynamic>.from(data);
    final inner = map['data'];

    if (inner is List) return inner;
    if (inner is Map) {
      final nested = Map<String, dynamic>.from(inner);
      for (final key in const ['categories', 'events', 'items']) {
        if (nested[key] is List) return nested[key] as List;
      }
    }

    for (final key in const ['categories', 'events', 'items']) {
      if (map[key] is List) return map[key] as List;
    }

    return const [];
  }

  List<EventModel> _parseEvents(dynamic data) {
    final list = _extractList(data);
    final parsed = <EventModel>[];
    for (final item in list) {
      if (item is! Map) continue;
      try {
        parsed.add(EventModel.fromJson(Map<String, dynamic>.from(item)));
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[EventController] event item parse failed: $e');
        }
      }
    }
    return parsed;
  }

  /// Public approved feed + creator's own events (incl. pending review).
  List<EventModel> get displayEvents {
    final seen = <int>{};
    final merged = <EventModel>[];
    for (final event in myEvents) {
      if (seen.add(event.id)) merged.add(event);
    }
    for (final event in allEvents) {
      if (seen.add(event.id)) merged.add(event);
    }
    return merged;
  }

  Future<void> refreshFeed({
    bool refresh = false,
    String? categorySlug,
    String? eventType,
    String? search,
  }) async {
    if (refresh) myEventsLoaded.value = false;
    await Future.wait([
      fetchMyEvents(),
      fetchAllEvents(
        refresh: refresh,
        categorySlug: categorySlug,
        eventType: eventType,
        search: search,
      ),
    ]);
  }

  Future<void> fetchAllEvents({
    bool refresh = false,
    String? categorySlug,
    String? eventType,
    String? search,
  }) async {
    if (isPaginating.value) return;
    if (!refresh && isLimit.value) return;

    if (refresh) {
      _page = 1;
      isLimit.value = false;
      allEvents.clear();
    }

    if (_page == 1) {
      isLoading.value = true;
    } else {
      isPaginating.value = true;
    }

    try {
      final cancelToken = refresh
          ? beginOperation('eventFeed')
          : (_activeFeedToken ?? requestCancelToken);
      if (refresh) {
        _activeFeedToken = cancelToken;
      }

      final res = await _services.getAllEvents(
        page: _page,
        limit: _limit,
        categorySlug: categorySlug,
        eventType: eventType,
        search: search,
        cancelToken: cancelToken,
      );

      if (res?.statusCode == 200) {
        final events = _parseEvents(res!.data);

        if (events.length < _limit) isLimit.value = true;
        allEvents.addAll(events);
        _page++;
      }
    } catch (e) {
      if (isCancelledError(e)) return;
      if (kDebugMode) debugPrint('[EventController] fetchAllEvents: $e');
    } finally {
      isLoading.value = false;
      isPaginating.value = false;
    }
  }

  Future<void> fetchMyEvents() async {
    try {
      final res = await _services.getMyEvents(cancelToken: requestCancelToken);
      if (res?.statusCode == 200) {
        myEvents.assignAll(_parseEvents(res!.data));
      } else if (kDebugMode) {
        debugPrint(
          '[EventController] fetchMyEvents failed: status=${res?.statusCode}',
        );
      }
    } catch (e) {
      if (isCancelledError(e)) return;
      if (kDebugMode) debugPrint('[EventController] fetchMyEvents: $e');
    } finally {
      myEventsLoaded.value = true;
    }
  }

  Future<void> fetchEventById(String id) async {
    isLoading.value = true;
    final cancelToken = beginOperation('eventDetail');
    try {
      final res = await _services.getEventById(id, cancelToken: cancelToken);
      if (res?.statusCode == 200) {
        final data = res!.data;
        Map<String, dynamic> json = {};
        if (data is Map) {
          final inner = data['data'];
          if (inner is Map) {
            json = Map<String, dynamic>.from(inner);
          } else {
            json = Map<String, dynamic>.from(data);
          }
        }
        final event = EventModel.fromJson(json);
        final currentUserId =
            Get.find<NavigationController>().currentUser.value?.id ?? '';
        final isOrganizer = event.organizers
            .any((o) => o.userId == currentUserId);
        if (isOrganizer) registeredIds.add(event.id);
        selectedEvent.value = event;
      }
    } catch (e) {
      if (isCancelledError(e)) return;
      if (kDebugMode) debugPrint('[EventController] fetchEventById: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateEvent(String eventId, Map<String, dynamic> data) async {
    isLoading.value = true;
    lastError.value = null;
    try {
      final res = await _services.updateEvent(eventId, data,
          cancelToken: requestCancelToken);
      if (res?.statusCode == 200) {
        await fetchMyEvents();
        if (selectedEvent.value?.id.toString() == eventId) {
          await fetchEventById(eventId);
        }
        return true;
      }
      final msg = res?.data is Map
          ? res!.data['message'] as String? ?? 'Failed to update event'
          : 'Failed to update event';
      lastError.value = msg;
      return false;
    } catch (e) {
      if (isCancelledError(e)) return false;
      lastError.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createEvent(Map<String, dynamic> data) async {
    isLoading.value = true;
    lastError.value = null;
    try {
      final res = await _services.createEvent(data,
          cancelToken: requestCancelToken);
      if (res?.statusCode == 201 || res?.statusCode == 200) {
        await fetchMyEvents();
        return true;
      }
      final msg = res?.data is Map
          ? res!.data['message'] as String? ?? 'Failed to create event'
          : 'Failed to create event';
      lastError.value = msg;
      return false;
    } catch (e) {
      lastError.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> register(int eventId) async {
    try {
      final res = await _services.registerEvent(eventId.toString(),
          cancelToken: requestCancelToken);
      if (res?.statusCode == 201 || res?.statusCode == 200) {
        registeredIds.add(eventId);
        allEvents.refresh();
        return true;
      }
      final msg = res?.data is Map
          ? res!.data['message'] as String? ?? 'Registration failed'
          : 'Registration failed';
      lastError.value = msg;
      return false;
    } catch (e) {
      lastError.value = e.toString();
      return false;
    }
  }

  Future<bool> cancelRegistration(int eventId) async {
    try {
      final res = await _services.cancelRegistration(eventId.toString(),
          cancelToken: requestCancelToken);
      if (res?.statusCode == 200) {
        registeredIds.remove(eventId);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  bool isRegistered(int eventId) => registeredIds.contains(eventId);

  Future<bool> sendTeamRequest(int eventId, Map<String, dynamic> data) async {
    try {
      final res = await _services.sendTeamRequest(eventId.toString(), data,
          cancelToken: requestCancelToken);
      return res?.statusCode == 201 || res?.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  void filterByCategory(String? slug) {
    fetchAllEvents(refresh: true, categorySlug: slug);
  }
}
