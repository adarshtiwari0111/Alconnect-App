import 'package:alconnect/core/widgets/skeletons/feed_skeletons.dart';
import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:alconnect/features/events/presentation/controllers/event_controller.dart';
import 'package:alconnect/features/events/presentation/widgets/event_feed_card.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/models/event/event_category_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class DiscoverEventsScreen extends StatefulWidget {
  const DiscoverEventsScreen({super.key});

  @override
  State<DiscoverEventsScreen> createState() => _DiscoverEventsScreenState();
}

class _DiscoverEventsScreenState extends State<DiscoverEventsScreen> {
  final _ctrl = Get.find<EventController>();
  final _navCtrl = Get.find<NavigationController>();
  final _search = TextEditingController();

  String? _selectedSlug;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _onCategoryTap(EventCategory? cat) {
    setState(() => _selectedSlug = cat?.slug);
    _ctrl.fetchAllEvents(
      refresh: true,
      categorySlug: cat?.slug,
      search: _searchQuery,
    );
  }

  String? get _searchQuery {
    final q = _search.text.trim();
    return q.isEmpty ? null : q;
  }

  void _onSearch(String q) {
    _ctrl.fetchAllEvents(
      refresh: true,
      categorySlug: _selectedSlug,
      search: q.trim().isEmpty ? null : q.trim(),
    );
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is! ScrollUpdateNotification) return false;
    if (notification.metrics.pixels <
        notification.metrics.maxScrollExtent - 300) {
      return false;
    }
    if (_ctrl.isPaginating.value || _ctrl.isLimit.value) return false;

    _ctrl.fetchAllEvents(
      categorySlug: _selectedSlug,
      search: _searchQuery,
    );
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      floatingActionButton: FloatingActionButton(
        heroTag: 'event_fab',
        backgroundColor: AppColors.primary,
        onPressed: () async {
          final result = await Get.toNamed(AppRoutes.eventCreate);
          if (result == true) {
            await _ctrl.refreshFeed(
              refresh: true,
              categorySlug: _selectedSlug,
              search: _searchQuery,
            );
          }
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (_, __) => [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildSearch()),
            SliverToBoxAdapter(child: _buildCategoryBar()),
          ],
          body: Obx(() {
            final events = _ctrl.displayEvents;
            if (events.isEmpty &&
                (!_ctrl.myEventsLoaded.value || _ctrl.isLoading.value)) {
              return FeedSkeletons.eventList();
            }
            if (events.isEmpty) {
              return _buildEmpty();
            }
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => _ctrl.refreshFeed(
                refresh: true,
                categorySlug: _selectedSlug,
                search: _searchQuery,
              ),
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScrollNotification,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: events.length +
                      (_ctrl.isPaginating.value ? 1 : 0),
                  itemBuilder: (_, i) {
                    if (i == events.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final event = events[i];
                    final currentUserId =
                        _navCtrl.currentUser.value?.id ?? '';
                    return EventFeedCard(
                      event: event,
                      isRegistered: _ctrl.isRegistered(event.id),
                      isOwner: event.creatorId == currentUserId,
                      onTap: () => Get.toNamed(
                        AppRoutes.eventDetails,
                        arguments: event.id.toString(),
                      ),
                      onRegister: () => _ctrl.register(event.id),
                      onEdit: event.canEdit &&
                              event.creatorId == currentUserId
                          ? () async {
                              final result = await Get.toNamed(
                                AppRoutes.eventEdit,
                                arguments: event.id.toString(),
                              );
                              if (result == true) {
                                await _ctrl.refreshFeed(
                                  refresh: true,
                                  categorySlug: _selectedSlug,
                                  search: _searchQuery,
                                );
                              }
                            }
                          : null,
                    );
                  },
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildHeader() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Discover ',
                          style: AppTextStyles.style(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: 'Events',
                          style: AppTextStyles.style(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Find exciting events happening around you.',
                    style: AppTextStyles.style(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Get.toNamed(AppRoutes.eventMyEvents),
              icon: Icon(Iconsax.calendar_1, color: AppColors.textPrimary),
              tooltip: 'My Events',
            ),
            IconButton(
              onPressed: () => _navCtrl.selectedIndex.value = 3,
              icon: Icon(
                Icons.notifications_outlined,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );

  Widget _buildSearch() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: TextField(
          controller: _search,
          onSubmitted: _onSearch,
          style: AppTextStyles.style(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search events...',
            hintStyle: AppTextStyles.style(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
            prefixIcon: Icon(Icons.search, color: AppColors.textSecondary),
            suffixIcon: _search.text.isNotEmpty
                ? IconButton(
                    icon: Icon(
                      Icons.clear,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                    onPressed: () {
                      _search.clear();
                      _onSearch('');
                    },
                  )
                : null,
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(50),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      );

  Widget _buildCategoryBar() => Obx(() {
        if (_ctrl.isCategoryLoading.value) {
          return const SizedBox(
            height: 52,
            child: Center(child: LinearProgressIndicator()),
          );
        }
        final cats = _ctrl.categories;
        return SizedBox(
          height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            itemCount: cats.length + 1,
            itemBuilder: (_, i) {
              if (i == 0) {
                final isSelected = _selectedSlug == null;
                return _categoryChip(
                  label: 'All Events',
                  icon: Icons.event_rounded,
                  color: AppColors.primary,
                  isSelected: isSelected,
                  onTap: () => _onCategoryTap(null),
                );
              }
              final cat = cats[i - 1];
              return _categoryChip(
                label: cat.name,
                icon: cat.iconData,
                color: cat.flutterColor,
                isSelected: _selectedSlug == cat.slug,
                onTap: () => _onCategoryTap(cat),
              );
            },
          ),
        );
      });

  Widget _categoryChip({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : AppColors.border,
            width: isSelected ? 0 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? Colors.white : color,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.style(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.calendar_remove,
              size: 56,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No events yet',
              style: AppTextStyles.style(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Be the first to create an event!',
              style: AppTextStyles.style(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.eventCreate),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Create Event'),
            ),
          ],
        ),
      );
}
