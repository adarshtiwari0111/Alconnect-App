import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/core/widgets/skeletons/feed_skeletons.dart';
import 'package:alconnect/features/business/presentation/constants/business_form_constants.dart';
import 'package:alconnect/features/business/presentation/controllers/business_controller.dart';
import 'package:alconnect/features/business/presentation/widgets/business_feed_card.dart';
import 'package:alconnect/features/business/presentation/widgets/show_business_interest_sheet.dart';
import 'package:alconnect/features/explore/presentation/controllers/explore_controller.dart';
import 'package:alconnect/features/explore/presentation/pages/explore_theme.dart';
import 'package:alconnect/features/explore/presentation/pages/explore_widgets.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/models/BusinessModel.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ExploreBusinessTab extends StatelessWidget {
  const ExploreBusinessTab({
    super.key,
    required this.theme,
    required this.ctrl,
    required this.businessCtrl,
    required this.showFab,
  });

  final ExploreTheme theme;
  final ExploreController ctrl;
  final BusinessController businessCtrl;
  final bool showFab;

  @override
  Widget build(BuildContext context) {
    final navCtrl = Get.find<NavigationController>();
    return Obx(() {
      if (ctrl.isBusinessLoading.value && ctrl.businesses.isEmpty) {
        return FeedSkeletons.businessList();
      }

      const fabScrollClearance = 88.0;
      final userId = navCtrl.currentUser.value?.id;
      final businesses = ctrl.businesses;

      final scrollBody = RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => ctrl.loadBusinesses(forceRefresh: true),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildBusinessFilters(context)),
            businesses.isEmpty
                ? SliverFillRemaining(
                    child: ExploreEmptyState(
                      message: ctrl.hasBusinessFilters ||
                              ctrl.searchQuery.value.isNotEmpty
                          ? 'No businesses match your search or filters.'
                          : 'No businesses listed yet.',
                      theme: theme,
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) {
                          final business = businesses[i];
                          final isOwner =
                              userId != null && business.ownerId == userId;
                          return Obx(() {
                            final sent =
                                businessCtrl.sentInterestsFor(business.id);
                            return BusinessFeedCard(
                              business: business,
                              isOwner: isOwner,
                              sentInterestTypes: sent,
                              onViewDetails: () => Get.toNamed(
                                AppRoutes.businessDetails,
                                arguments: business.id,
                              ),
                              onEdit: isOwner
                                  ? () => Get.toNamed(
                                        AppRoutes.businessEdit,
                                        arguments: business,
                                      )
                                  : null,
                              onShowInterest: isOwner
                                  ? null
                                  : () => _openShowInterest(context, business),
                            );
                          });
                        },
                        childCount: businesses.length,
                      ),
                    ),
                  ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            const SliverToBoxAdapter(
                child: SizedBox(height: fabScrollClearance)),
          ],
        ),
      );

      if (!showFab) return scrollBody;

      final bottomPad = MediaQuery.paddingOf(context).bottom +
          kBottomNavigationBarHeight +
          16;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          scrollBody,
          Positioned(
            right: 16,
            bottom: bottomPad,
            child: FloatingActionButton(
              onPressed: () => _openCreateBusiness(),
              backgroundColor: AppColors.primary,
              elevation: 4,
              child: const Icon(Icons.add, color: AppColors.white, size: 28),
            ),
          ),
        ],
      );
    });
  }

  Future<void> _openCreateBusiness() async {
    final created = await Get.toNamed(AppRoutes.businessCreate);
    if (created == true) {
      ctrl.loadBusinesses(forceRefresh: true);
    }
  }

  Future<void> _openShowInterest(
    BuildContext context,
    BusinessModel business,
  ) async {
    await businessCtrl.loadMyInterestsForBusiness(business.id);
    if (!context.mounted) return;

    final sent = businessCtrl.sentInterestsFor(business.id);
    final result = await showBusinessInterestSheet(
      context: context,
      business: business,
      sentInterestTypes: sent,
      onSubmit: (type, message) => businessCtrl.showInterest(
        business.id,
        type,
        message: message,
      ),
    );

    if (result == true) {
      Get.snackbar(
        'Interest sent',
        'Your interest in ${business.name} was sent to the owner.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } else {
      final error = businessCtrl.lastErrorMessage.value;
      if (error != null && error.isNotEmpty) {
        Get.snackbar(
          'Could not send interest',
          error,
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
      }
    }
  }

  Widget _buildBusinessFilters(BuildContext context) {
    return Obx(() {
      final industry = ctrl.selectedIndustry.value;
      final stage = ctrl.selectedStage.value;
      final domain = ctrl.selectedDomain.value;
      final domainOptions = industry != null && industry.isNotEmpty
          ? BusinessFormConstants.domainsByIndustry[industry] ??
              const ['Other']
          : const <String>[];
      final ownership = ctrl.businessOwnershipFilter.value;
      final activeCount = [
        stage,
        industry,
        domain,
        if (ownership == 'mine') ownership,
      ].where((value) => (value ?? '').isNotEmpty).length;

      return Container(
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(
          color: theme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: theme.isDark ? 0.2 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Filter businesses',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: theme.textPrimary,
                        ),
                      ),
                      Text(
                        'Stage, industry, domain & ownership',
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (activeCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Text(
                      '$activeCount active',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ownershipFilterChip(
                    label: 'Yours',
                    selected: ownership == 'mine',
                    onTap: () => ctrl.setBusinessOwnershipFilter('mine'),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _ownershipFilterChip(
                    label: 'Others',
                    selected: ownership == 'others',
                    onTap: () => ctrl.setBusinessOwnershipFilter('others'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _businessFilterChip(
                    icon: Icons.rocket_launch_outlined,
                    label: 'Stage',
                    value: stage,
                    onTap: () => _openBusinessFilterSheet(
                      context: context,
                      title: 'Stage',
                      options: BusinessFormConstants.stageOptions,
                      selected: stage,
                      onSelected: ctrl.setBusinessStage,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _businessFilterChip(
                    icon: Icons.category_outlined,
                    label: 'Industry',
                    value: industry,
                    onTap: () => _openBusinessFilterSheet(
                      context: context,
                      title: 'Industry',
                      options: BusinessFormConstants.industries,
                      selected: industry,
                      onSelected: ctrl.setBusinessIndustry,
                      searchable: true,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _businessFilterChip(
                    icon: Icons.layers_outlined,
                    label: 'Domain',
                    value: domain,
                    enabled: industry != null && industry.isNotEmpty,
                    onTap: () => _openBusinessFilterSheet(
                      context: context,
                      title: 'Domain',
                      options: domainOptions,
                      selected: domain,
                      onSelected: ctrl.setBusinessDomain,
                      searchable: true,
                    ),
                  ),
                ),
              ],
            ),
            if (ctrl.hasBusinessFilters) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: ctrl.clearBusinessFilters,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.close_rounded,
                      size: 14, color: AppColors.errorText),
                  label: const Text(
                    'Clear filters',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.errorText,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }

  Future<void> _openBusinessFilterSheet({
    required BuildContext context,
    required String title,
    required List<String> options,
    required String? selected,
    required ValueChanged<String?> onSelected,
    bool searchable = false,
  }) async {
    final queryController = TextEditingController();
    var filtered = List<String>.from(options);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            void applyQuery(String query) {
              final normalized = query.trim().toLowerCase();
              setSheetState(() {
                filtered = normalized.isEmpty
                    ? List<String>.from(options)
                    : options
                        .where((o) => o.toLowerCase().contains(normalized))
                        .toList();
              });
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: DraggableScrollableSheet(
                initialChildSize: searchable ? 0.72 : 0.55,
                minChildSize: 0.35,
                maxChildSize: 0.92,
                expand: false,
                builder: (_, scrollController) {
                  return Container(
                    decoration: BoxDecoration(
                      color: theme.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(22),
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: theme.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: theme.textPrimary,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => Navigator.pop(sheetContext),
                                icon: Icon(Icons.close_rounded,
                                    color: theme.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        if (searchable) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: TextField(
                              controller: queryController,
                              onChanged: applyQuery,
                              style: TextStyle(
                                fontSize: 14,
                                color: theme.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search $title...',
                                hintStyle: TextStyle(
                                  color: theme.textSecondary,
                                  fontSize: 14,
                                ),
                                prefixIcon: Icon(Icons.search,
                                    color: theme.textSecondary, size: 20),
                                filled: true,
                                fillColor: theme.surfaceMuted,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: theme.border),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: theme.border),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                    color: AppColors.primary,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                        Expanded(
                          child: ListView.separated(
                            controller: scrollController,
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                            itemCount: filtered.length + 1,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 6),
                            itemBuilder: (_, index) {
                              if (index == 0) {
                                final isSelected = selected == null;
                                return _filterSheetOption(
                                  label: 'All $title',
                                  isSelected: isSelected,
                                  onTap: () {
                                    onSelected(null);
                                    Navigator.pop(sheetContext);
                                  },
                                );
                              }

                              final option = filtered[index - 1];
                              final isSelected = selected == option;
                              return _filterSheetOption(
                                label: option,
                                isSelected: isSelected,
                                onTap: () {
                                  onSelected(option);
                                  Navigator.pop(sheetContext);
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );

    queryController.dispose();
  }

  Widget _filterSheetOption({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primarySurface : theme.surfaceMuted,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.primary : theme.border,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AppColors.primary : theme.textPrimary,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle_rounded,
                    size: 20, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _businessFilterChip({
    required IconData icon,
    required String label,
    required String? value,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    final isActive = value != null && value.isNotEmpty;
    final displayText = (value != null && value.isNotEmpty) ? value : label;

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(
              color: isActive ? AppColors.primarySurface : theme.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isActive ? AppColors.primary : theme.border,
                width: isActive ? 1.5 : 1,
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: isActive ? AppColors.primary : theme.textSecondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    displayText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isActive ? AppColors.primary : theme.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: isActive ? AppColors.primary : theme.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ownershipFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? AppColors.primarySurface : theme.surfaceMuted,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : theme.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.primary : theme.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
