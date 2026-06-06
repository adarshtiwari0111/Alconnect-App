// import 'package:alconnect/controllers/splash_controller.dart';
import 'package:alconnect/app/routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:alconnect/features/posts/presentation/controllers/post_controller.dart';

class NavigationMenu extends StatefulWidget {
  const NavigationMenu({
    super.key,
    this.navigationController,
    this.postController,
    this.notificationController,
  });

  final NavigationController? navigationController;
  final PostController? postController;
  final NotificationController? notificationController;

  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {
  // final splashController = Get.find<SplashController>();
  late final NavigationController navigationController;
  late final PostController postController;
  late final NotificationController notificationController;

  /// Startup future for first render.
  late Future<void> myData;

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
    navigationController =
      widget.navigationController ?? Get.find<NavigationController>();
    postController = widget.postController ?? Get.find<PostController>();
    notificationController =
      widget.notificationController ?? Get.find<NotificationController>();

    // Prebuild tabs once for persistent navigation state.
    _screens =
        navigationController.screens.map((builder) => builder()).toList();
    myData = getUserData();
  }

  /// Initial bootstrap fetch.
  ///
  /// Loads only missing data to avoid duplicate API calls when this widget is
  /// revisited.
  Future<void> getUserData() async {
    if (navigationController.currentUser.value == null) {
      await navigationController.getUser();
    }

    if (postController.allPosts.isEmpty) {
      await postController.fetchAllPosts();
    }

    await notificationController.ensureNotificationsLoaded();
  }

  Widget _buildNotificationsIcon(bool isActive) {
    final unread = notificationController.unreadCount.value;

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
    Theme.of(context);
    return FutureBuilder(
        future: myData,
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return ColoredBox(
              color: AppColors.surfaceMuted,
              child: Center(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Lottie.asset("assets/loader/loader.json",
                      width: 130, height: 130),
                ),
              ),
            );
          } else {
            return PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (didPop) return;
                if (navigationController.selectedIndex.value != 0) {
                  navigationController.selectedIndex.value = 0;
                } else {
                  // Already on home tab — exit the app.
                  SystemNavigator.pop();
                }
              },
              child: Scaffold(
              backgroundColor: AppColors.surfaceMuted,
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
                        icon: Icon(Icons.people_outline),
                        activeIcon: Icon(Icons.people),
                        label: 'Network',
                      ),
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.add_box_outlined),
                        activeIcon: Icon(Icons.add_box),
                        label: 'Post',
                      ),
                      BottomNavigationBarItem(
                        icon: _buildNotificationsIcon(false),
                        activeIcon: _buildNotificationsIcon(true),
                        label: 'Notifications',
                      ),
                      const BottomNavigationBarItem(
                        icon: Icon(Icons.business_outlined),
                        activeIcon: Icon(Icons.business),
                        label: 'Business',
                      ),
                    ],
                  ),
                ),
              ),
              body: Obx(
                () {
                  Theme.of(context);
                  return IndexedStack(
                    index: navigationController.selectedIndex.value,
                    children: _screens,
                  );
                },
              ),
            ),
            );
          }
        });
  }
}
