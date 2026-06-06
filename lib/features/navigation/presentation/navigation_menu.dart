import 'dart:async';

import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/core/services/connectivity_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/services/SocketService.dart';

import 'controller/navigation_controller.dart';
import 'widgets/app_drawer.dart';

import '../../notifications/presentation/controllers/notification_controller.dart';
import '../../posts/presentation/controllers/post_controller.dart';
import '../../chat/presentation/providers/inbox_provider.dart';
import '../../chat/presentation/providers/inbox_provider_wrapper.dart';
import 'package:provider/provider.dart';

class NavigationMenu extends StatefulWidget {
  const NavigationMenu({super.key});

  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {
  final navigationController = Get.find<NavigationController>();
  final postController = Get.find<PostController>();
  final notificationController = Get.find<NotificationController>();
  final connectivity = Get.find<ConnectivityService>();
  late final SocketService _socketService;
  late final Worker _connectivityWorker;

  Future<void>? _bootstrapSyncInFlight;
  bool _offlineBannerShown = false;

  /// Cached tab widgets.
  ///
  /// Built once and preserved in `IndexedStack` so tab switching does not
  /// recreate screens or refetch data from `initState` repeatedly.
  late final List<Widget> _screens;

  void signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void initState() {
    super.initState();
    _screens =
        navigationController.screens.map((builder) => builder()).toList();
    unawaited(bootstrapApp());

    _connectivityWorker = ever(connectivity.isOnline, (bool online) {
      if (online) {
        unawaited(backgroundSync(force: false));
      }
    });

    _socketService = Get.find<SocketService>();
    _socketService.connect();
  }

  @override
  void dispose() {
    _connectivityWorker.dispose();
    super.dispose();
  }

  /// Cache-first bootstrap, then deduped background sync when online.
  Future<void> bootstrapApp() async {
    await Future.wait([
      navigationController.loadCachedUserIfNeeded(),
      postController.loadCachedPostsIfNeeded(),
    ]);

    if (!connectivity.isOnline.value) {
      _showOfflineBannerOnce();
      return;
    }

    // Ensure profile is available before the user opens the drawer.
    await navigationController.syncCurrentUser(
      source: UserSyncSource.bootstrap,
      force: !navigationController.isDrawerProfileReady,
      silent: navigationController.currentUser.value != null,
    );

    unawaited(backgroundSync(force: false));
  }

  /// Fetch fresh user, posts, and notifications in parallel (deduped).
  Future<void> backgroundSync({bool force = false}) async {
    if (_bootstrapSyncInFlight != null) {
      return _bootstrapSyncInFlight;
    }

    _bootstrapSyncInFlight = Future.wait([
      navigationController.syncCurrentUser(
        source: UserSyncSource.bootstrap,
        force: force || !navigationController.isDrawerProfileReady,
        silent: true,
      ),
      postController.syncFeed(
        source: FeedSyncSource.bootstrap,
        force: force,
        silent: true,
      ),
      notificationController.ensureNotificationsLoaded(),
    ]).whenComplete(() => _bootstrapSyncInFlight = null);

    return _bootstrapSyncInFlight;
  }

  void _showOfflineBannerOnce() {
    if (_offlineBannerShown) return;
    _offlineBannerShown = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.snackbar(
        '📶 You\'re offline',
        'Showing your last saved data. Pull to refresh when online.',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(12),
        isDismissible: true,
      );
    });
  }

  Widget _buildNotificationsIcon(bool isActive, int unread) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(
          isActive ? Icons.notifications : Icons.notifications_none_outlined,
        ),
        if (unread > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
              padding: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.surface, width: 1.5),
              ),
              child: Center(
                child: Text(
                  unread > 99 ? '99+' : '$unread',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return InboxProviderWrapper(
      child: Consumer<InboxProvider>(
        builder: (context, inboxProvider, _) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              if (navigationController.selectedIndex.value != 0) {
                navigationController.selectedIndex.value = 0;
              } else {
                SystemNavigator.pop();
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.surfaceMuted,
              drawer: const AppDrawer(),
              onDrawerChanged: (isOpen) {
                if (isOpen) {
                  unawaited(navigationController.refreshDrawerProfile());
                }
              },
              bottomNavigationBar: Obx(
                () => Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      top: BorderSide(color: AppColors.border),
                    ),
                  ),
                  child: BottomNavigationBar(
                    type: BottomNavigationBarType.fixed,
                    backgroundColor: AppColors.surface,
                    elevation: 0,
                    currentIndex: navigationController.selectedIndex.value,
                    onTap: (index) {
                      navigationController.selectedIndex.value = index;
                    },
                    selectedItemColor: AppColors.primary,
                    unselectedItemColor: AppColors.textSecondary,
                    selectedFontSize: 11,
                    unselectedFontSize: 11,
                    iconSize: 26,
                    selectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 11,
                    ),
                    items: [
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.home_outlined),
                        activeIcon: Icon(Icons.home),
                        label: 'Home',
                      ),
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.explore_outlined),
                        activeIcon: Icon(Icons.explore),
                        label: 'Explore',
                      ),
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.add_box_outlined),
                        activeIcon: Icon(Icons.add_box),
                        label: 'Post',
                      ),
                      BottomNavigationBarItem(
                        icon: _buildNotificationsIcon(
                            false, notificationController.unreadCount.value),
                        activeIcon: _buildNotificationsIcon(
                            true, notificationController.unreadCount.value),
                        label: 'Notifications',
                      ),
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.calendar_today_outlined),
                        activeIcon: Icon(Icons.calendar_today),
                        label: 'Events',
                      ),
                    ],
                  ),
                ),
              ),
              body: Obx(
                () => IndexedStack(
                  index: navigationController.selectedIndex.value,
                  children: _screens,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
