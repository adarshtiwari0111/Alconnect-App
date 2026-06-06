import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/contracts/service_contracts.dart';
import '../../../chat/data/services/ChatService.dart';
import '../../../jobs/data/services/JobServices.dart';
import '../../../navigation/presentation/controller/navigation_controller.dart';
import '../controllers/notification_controller.dart';
import 'notification_navigation_service.dart';

class NotificationEventDelegate implements INotificationEventDelegate {
  final NotificationNavigationService _navigationService;

  NotificationEventDelegate({
    required NotificationNavigationService navigationService,
  }) : _navigationService = navigationService;

  @override
  Future<void> syncOnResume() async {
    if (!Get.isRegistered<NotificationController>()) {
      return;
    }

    await Get.find<NotificationController>()
        .fetchNotifications(forceRefresh: true);
  }

  @override
  void handleNotificationTap(Map<String, dynamic> data) {
    final type = (data['type'] as String?)?.toUpperCase();
    final chatId = (data['chatId'] as String?)?.trim();

    if (type == 'MESSAGE' && chatId != null && chatId.isNotEmpty) {
      _openChatById(chatId);
      return;
    }

    final destination = _navigationService.destinationFor(data);

    switch (destination) {
      case NotificationDestination.networkTab:
        _openNavigationTab(1);
        break;
      case NotificationDestination.homeTab:
        _openNavigationTab(0);
        break;
      case NotificationDestination.exploreTab:
        _openNavigationTab(1);
        _openJobFromPushData(data);
        break;
      case NotificationDestination.inbox:
        if (Get.currentRoute != AppRoutes.inbox) {
          Get.toNamed(AppRoutes.inbox);
        }
        break;
      case NotificationDestination.businessInterests:
        _openBusinessInterestsFromPushData(data);
        break;
    }
  }

  Future<void> _openBusinessInterestsFromPushData(
    Map<String, dynamic> data,
  ) async {
    final nested = data['data'];
    final nestedMap =
        nested is Map<String, dynamic> ? nested : <String, dynamic>{};
    final payload = data['payload'];
    final payloadMap =
        payload is Map<String, dynamic> ? payload : <String, dynamic>{};
    final payloadData = payloadMap['data'];
    final payloadDataMap = payloadData is Map<String, dynamic>
        ? payloadData
        : <String, dynamic>{};

    final businessId = (data['businessId'] ??
            nestedMap['businessId'] ??
            payloadDataMap['businessId'])
        ?.toString()
        .trim() ??
        '';
    if (businessId.isEmpty) return;

    if (Get.currentRoute != AppRoutes.navigation) {
      Get.offAllNamed(AppRoutes.navigation);
    }

    await Get.toNamed(AppRoutes.businessInterests, arguments: businessId);
  }

  Future<void> _openJobFromPushData(Map<String, dynamic> data) async {
    final nested = data['data'];
    final nestedMap =
        nested is Map<String, dynamic> ? nested : <String, dynamic>{};
    final jobId = (data['jobId'] ?? nestedMap['jobId'])?.toString().trim() ?? '';
    if (jobId.isEmpty || !Get.isRegistered<JobServices>()) return;

    final job = await Get.find<JobServices>().getJobById(jobId);
    if (job != null) {
      await Get.toNamed(AppRoutes.jobDetails, arguments: job);
    }
  }

  Future<void> _openChatById(String chatId) async {
    if (!Get.isRegistered<ChatService>()) {
      if (Get.currentRoute != AppRoutes.inbox) {
        Get.toNamed(AppRoutes.inbox);
      }
      return;
    }

    final chat = await Get.find<ChatService>().getChatById(chatId);

    if (chat == null) {
      if (Get.currentRoute != AppRoutes.inbox) {
        Get.toNamed(AppRoutes.inbox);
      }
      return;
    }

    Get.toNamed(
      AppRoutes.chat,
      arguments: {'chat': chat},
    );
  }

  void _openNavigationTab(int index) {
    if (Get.isRegistered<NavigationController>()) {
      Get.find<NavigationController>().selectedIndex.value = index;
    }

    if (Get.currentRoute != AppRoutes.navigation) {
      Get.offAllNamed(AppRoutes.navigation);
    }
  }
}
