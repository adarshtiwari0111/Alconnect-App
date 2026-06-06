import 'dart:async';

import 'package:alconnect/controllers/splash_controller.dart';
import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/core/widgets/skeletons/feed_skeletons.dart';
import 'package:alconnect/core/services/connectivity_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../../navigation/presentation/controller/navigation_controller.dart';
import '../controllers/post_controller.dart';
import 'package:alconnect/widgets/t_custom_app_bar.dart';
import 'package:alconnect/features/posts/presentation/pages/TPostCardWidget.dart';
// import '../models/post/post_model.dart';

/// Main feed screen with post listing, pull-to-refresh, and pagination.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController textEditingController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;

  final NavigationController _navigationController =
      Get.find<NavigationController>();
  final PostController _postController = Get.find<PostController>();

  final SplashController _splashController = Get.find<SplashController>();

  bool _isFetchingMore = false;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_scrollListener);
    textEditingController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      final query = textEditingController.text.trim();
      _postController.refreshPosts(search: query);
    });
  }

  void _scrollListener() {
    // Pagination — debounced
    if (!_isFetchingMore &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300) {
      _isFetchingMore = true;
      _postController.fetchAllPosts().whenComplete(() {
        _isFetchingMore = false;
      });
    }

    // Hide/show AppBar on scroll
    if (_scrollController.position.userScrollDirection ==
        ScrollDirection.reverse) {
      _postController.isVisible.value = false;
    } else if (_scrollController.position.userScrollDirection ==
        ScrollDirection.forward) {
      _postController.isVisible.value = true;
    }
  }

  Future<void> _onRefresh() async {
    await _postController.refreshPosts();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: AppColors.surface,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      ),
      child: ColoredBox(
        color: AppColors.surfaceMuted,
        child: SafeArea(
          child: Stack(
            children: [
              Obx(() {
                final isOnline = Get.find<ConnectivityService>().isOnline.value;
                if (isOnline) return const SizedBox.shrink();
                return Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    color: const Color(0xFF1E1B4B).withValues(alpha: 0.92),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.wifi_off_rounded,
                          size: 14,
                          color: Color(0xFFB794F4),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Offline — showing saved posts',
                          style: AppTextStyles.helper(
                            color: const Color(0xFFEEE6FF),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              _buildPostList(),
              _buildTopBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPostList() {
    return Obx(
      () {
        final showSkeleton = _postController.allPosts.isEmpty &&
            _postController.isPaginating.value;

        if (showSkeleton) {
          return Padding(
            padding: EdgeInsets.only(
              top: _postController.isVisible.value ? 64 : 0,
            ),
            child: FeedSkeletons.postList(
              padding: const EdgeInsets.fromLTRB(15, 8, 15, 24),
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.only(
            top: _postController.isVisible.value ? 64 : 0,
          ),
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(15, 8, 15, 24),
              itemCount: _postController.allPosts.length + 1,
              itemBuilder: (context, index) {
                if (index < _postController.allPosts.length) {
                  final post = _postController.allPosts[index];
                  return TPostCardWidget(post: post);
                }

                if (_splashController.isLoading.value) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }

                if (_postController.isLimit.value) {
                  return Column(
                    children: [
                      Lottie.asset(
                        "assets/loader/caught_up.json",
                        width: 100,
                        height: 100,
                      ),
                      Text(
                        "You're all caught up!",
                        style: AppTextStyles.textTheme.titleMedium?.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar() {
    return Obx(() {
      final currentUser = _navigationController.currentUser.value;

      return AnimatedPositioned(
        duration: const Duration(milliseconds: 300),
        top: _postController.isVisible.value ? 0 : -64,
        left: 0,
        right: 0,
        child: TCustomAppBar(
          currentUser: currentUser,
          textEditingController: textEditingController,
          onLeadingPressed: () {
            Scaffold.of(context).openDrawer();
          },
          onActionPressed: () {
            Get.toNamed(AppRoutes.inbox);
          },
        ),
      );
    });
  }
}
