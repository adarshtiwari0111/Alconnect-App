import 'dart:async';

import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/core/widgets/skeletons/feed_skeletons.dart';
import 'package:alconnect/features/explore/presentation/controllers/explore_controller.dart';
import 'package:alconnect/features/explore/presentation/pages/explore_theme.dart';
import 'package:alconnect/features/explore/presentation/pages/explore_widgets.dart';
import 'package:alconnect/features/jobs/presentation/widgets/job_feed_card.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/models/user/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExploreJobsTab extends StatefulWidget {
  const ExploreJobsTab({
    super.key,
    required this.theme,
    required this.ctrl,
    required this.isActive,
  });

  final ExploreTheme theme;
  final ExploreController ctrl;
  final bool isActive;

  @override
  State<ExploreJobsTab> createState() => _ExploreJobsTabState();
}

class _ExploreJobsTabState extends State<ExploreJobsTab> {
  bool _fabMenuOpen = false;

  @override
  void didUpdateWidget(covariant ExploreJobsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isActive && _fabMenuOpen) {
      setState(() => _fabMenuOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (widget.ctrl.isJobsLoading.value && widget.ctrl.jobs.isEmpty) {
        return FeedSkeletons.jobList();
      }

      final nav = Get.isRegistered<NavigationController>()
          ? Get.find<NavigationController>()
          : null;
      final user = nav?.currentUser.value;
      final showJobsFab = user != null;
      final canPostJobs = user?.canPostJobsEffective == true;
      final fabScrollClearance = showJobsFab ? 72.0 : 0.0;

      final scrollBody = RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => widget.ctrl.loadJobs(forceRefresh: true),
        child: NotificationListener<ScrollNotification>(
          onNotification: _onJobsScroll,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExploreSectionHeader(
                      title: 'Explore opportunities',
                      theme: widget.theme,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          GestureDetector(
                            onTap: widget.ctrl.toggleJobSort,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Sort: ${widget.ctrl.jobsSortLatest.value ? 'Latest' : 'Oldest'}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(Icons.keyboard_arrow_down_rounded,
                                    size: 18, color: AppColors.primary),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              widget.ctrl.jobs.isEmpty
                  ? SliverFillRemaining(
                      child: ExploreEmptyState(
                        message: 'No jobs available right now.',
                        theme: widget.theme,
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) {
                            final job = widget.ctrl.jobs[i];
                            final isOwner = widget.ctrl.isJobOwnedByCurrentUser(
                              job,
                              user?.id,
                            );
                            return JobFeedCard(
                              job: job,
                              isOwner: isOwner,
                              onApply: () => Get.toNamed(
                                AppRoutes.jobDetails,
                                arguments: job,
                              ),
                              onEdit: () async {
                                final updated = await Get.toNamed(
                                  AppRoutes.jobPost,
                                  arguments: {'job': job},
                                );
                                if (updated == true) {
                                  widget.ctrl.loadJobs(forceRefresh: true);
                                }
                              },
                              onViewDetails: () => Get.toNamed(
                                AppRoutes.jobDetails,
                                arguments: job,
                              ),
                            );
                          },
                          childCount: widget.ctrl.jobs.length,
                        ),
                      ),
                    ),
              if (widget.ctrl.isJobsPaginating.value)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 16)),
              SliverToBoxAdapter(child: SizedBox(height: fabScrollClearance)),
            ],
          ),
        ),
      );

      if (!showJobsFab) {
        return scrollBody;
      }

      final bottomPad = MediaQuery.paddingOf(context).bottom +
          kBottomNavigationBarHeight +
          16;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          scrollBody,
          if (_fabMenuOpen)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _fabMenuOpen = false),
                child: const SizedBox.expand(),
              ),
            ),
          Positioned(
            right: 16,
            bottom: bottomPad,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_fabMenuOpen) ...[
                  Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(12),
                    color: widget.theme.surface,
                    clipBehavior: Clip.antiAlias,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 200),
                      child: IntrinsicWidth(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            InkWell(
                              onTap: () async {
                                setState(() => _fabMenuOpen = false);
                                if (!canPostJobs) {
                                  Get.snackbar(
                                    'Verification required',
                                    'Verify your email and mobile number to post jobs.',
                                    snackPosition: SnackPosition.BOTTOM,
                                    duration: const Duration(seconds: 4),
                                  );
                                  return;
                                }
                                final posted = await Get.toNamed(
                                  AppRoutes.jobPost,
                                  arguments: {'jobType': 'Full-time'},
                                );
                                if (posted == true) {
                                  widget.ctrl.loadJobs(forceRefresh: true);
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                child: Text(
                                  'Post a Job',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: widget.theme.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            Divider(
                                height: 1,
                                thickness: 1,
                                color: widget.theme.border),
                            InkWell(
                              onTap: () async {
                                setState(() => _fabMenuOpen = false);
                                if (!canPostJobs) {
                                  Get.snackbar(
                                    'Verification required',
                                    'Verify your email and mobile number to post internships.',
                                    snackPosition: SnackPosition.BOTTOM,
                                    duration: const Duration(seconds: 4),
                                  );
                                  return;
                                }
                                final posted = await Get.toNamed(
                                  AppRoutes.jobPost,
                                  arguments: {'jobType': 'Internship'},
                                );
                                if (posted == true) {
                                  widget.ctrl.loadJobs(forceRefresh: true);
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                child: Text(
                                  'Post an Internship',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: widget.theme.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                FloatingActionButton(
                  backgroundColor: AppColors.primary,
                  elevation: 4,
                  onPressed: () =>
                      setState(() => _fabMenuOpen = !_fabMenuOpen),
                  child: const Icon(Icons.add, color: AppColors.white, size: 28),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  bool _nearScrollEnd(ScrollNotification notification) {
    return notification.metrics.extentAfter < 300;
  }

  bool _onJobsScroll(ScrollNotification notification) {
    if (!_nearScrollEnd(notification)) return false;
    if (notification is! ScrollUpdateNotification &&
        notification is! ScrollEndNotification) {
      return false;
    }
    if (widget.ctrl.hasMoreJobs.value &&
        !widget.ctrl.isJobsPaginating.value &&
        !widget.ctrl.isJobsLoading.value) {
      unawaited(widget.ctrl.loadJobs(loadMore: true));
    }
    return false;
  }
}
