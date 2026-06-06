import 'dart:async';

import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/core/widgets/skeletons/feed_skeletons.dart';
import 'package:alconnect/features/connections/presentation/controllers/connection_controller.dart';
import 'package:alconnect/features/connections/presentation/widgets/invitations_preview_section.dart';
import 'package:alconnect/features/explore/presentation/controllers/explore_controller.dart';
import 'package:alconnect/features/explore/presentation/pages/explore_theme.dart';
import 'package:alconnect/features/explore/presentation/pages/explore_widgets.dart';
import 'package:alconnect/features/explore/presentation/widgets/people_feed_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExplorePeopleTab extends StatelessWidget {
  const ExplorePeopleTab({
    super.key,
    required this.theme,
    required this.ctrl,
    required this.connectionCtrl,
  });

  final ExploreTheme theme;
  final ExploreController ctrl;
  final ConnectionController connectionCtrl;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (connectionCtrl.isLoadingSuggestions.value &&
          connectionCtrl.suggestions.isEmpty) {
        return _peopleSkeleton();
      }
      if (connectionCtrl.lastErrorMessage.value != null &&
          connectionCtrl.suggestions.isEmpty &&
          !connectionCtrl.isLoadingSuggestions.value) {
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => _refreshPeopleTab(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: InvitationsPreviewSection(controller: connectionCtrl),
              ),
              SliverToBoxAdapter(
                child: _peopleSectionHeader('People you can connect with'),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: ExploreErrorState(
                  message: connectionCtrl.lastErrorMessage.value!,
                  theme: theme,
                  onRetry: () =>
                      connectionCtrl.fetchSuggestions(forceRefresh: true),
                ),
              ),
            ],
          ),
        );
      }
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => _refreshPeopleTab(),
        child: NotificationListener<ScrollNotification>(
          onNotification: _onPeopleScroll,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: InvitationsPreviewSection(controller: connectionCtrl),
              ),
              SliverToBoxAdapter(
                child: _peopleSectionHeader('People you can connect with'),
              ),
              connectionCtrl.suggestions.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      child: ExploreEmptyState(
                        message:
                            'No suggestions right now.\nCheck back later.',
                        theme: theme,
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 13,
                          crossAxisSpacing: 13,
                          childAspectRatio: 0.58,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (ctx, i) => PeopleFeedCard(
                            user: connectionCtrl.suggestions[i],
                            isSending: connectionCtrl.sendingRequestIds
                                .contains(connectionCtrl.suggestions[i].id),
                            onConnect: () =>
                                connectionCtrl.sendConnectionRequest(
                              connectionCtrl.suggestions[i].id,
                            ),
                          ),
                          childCount: connectionCtrl.suggestions.length,
                        ),
                      ),
                    ),
              if (connectionCtrl.isLoadingSuggestions.value &&
                  connectionCtrl.suggestions.isNotEmpty)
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
            ],
          ),
        ),
      );
    });
  }

  Future<void> _refreshPeopleTab() async {
    await Future.wait([
      connectionCtrl.fetchRequests(forceRefresh: true),
      connectionCtrl.fetchSentRequests(forceRefresh: true),
      connectionCtrl.fetchSuggestions(
        search: ctrl.searchQuery.value.trim().isEmpty
            ? null
            : ctrl.searchQuery.value.trim(),
        forceRefresh: true,
      ),
    ]);
  }

  bool _nearScrollEnd(ScrollNotification notification) {
    return notification.metrics.extentAfter < 300;
  }

  bool _onPeopleScroll(ScrollNotification notification) {
    if (!_nearScrollEnd(notification)) return false;
    if (notification is! ScrollUpdateNotification &&
        notification is! ScrollEndNotification) {
      return false;
    }
    if (connectionCtrl.hasMoreSuggestions.value &&
        !connectionCtrl.isLoadingSuggestions.value) {
      unawaited(connectionCtrl.fetchSuggestions(
        loadMore: true,
        search: ctrl.searchQuery.value.trim().isEmpty
            ? null
            : ctrl.searchQuery.value.trim(),
      ));
    }
    return false;
  }

  Widget _peopleSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 3,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: theme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _peopleSkeleton() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: InvitationsPreviewSection(controller: connectionCtrl),
        ),
        SliverToBoxAdapter(
          child: _peopleSectionHeader('People you can connect with'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 13,
              crossAxisSpacing: 13,
              childAspectRatio: 0.58,
            ),
            delegate: SliverChildBuilderDelegate(
              (_, __) => const PeopleCardSkeleton(),
              childCount: 6,
            ),
          ),
        ),
      ],
    );
  }
}
