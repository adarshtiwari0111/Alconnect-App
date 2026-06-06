import 'package:alconnect/app/theme/app_text_styles.dart';
import '../controllers/business_controller.dart';
import '../widgets/business_feed_card.dart';
import '../widgets/show_business_interest_sheet.dart';
import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/features/navigation/presentation/controller/navigation_controller.dart';
import 'package:alconnect/core/widgets/skeletons/feed_skeletons.dart';
import 'package:alconnect/app/routes/app_routes.dart';
import 'package:alconnect/models/BusinessModel.dart';
import 'package:alconnect/widgets/t_custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

/// Business hub with discover, owned businesses, and collaborations tabs.
class BusinessScreen extends StatefulWidget {
  const BusinessScreen({super.key});

  @override
  State<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends State<BusinessScreen>
    with SingleTickerProviderStateMixin {
  final NavigationController _navController = Get.find<NavigationController>();
  final BusinessController _businessController = Get.find<BusinessController>();

  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);

    if (_businessController.allBusinesses.isEmpty) {
      _businessController.fetchAllBusinesses();
    }

    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;

      switch (_tabController.index) {
        case 0:
          if (_businessController.allBusinesses.isEmpty) {
            _businessController.fetchAllBusinesses();
          }
          break;
        case 1:
          if (_businessController.myBusinesses.isEmpty) {
            _businessController.fetchMyBusinesses();
          }
          break;
        case 2:
          if (_businessController.collaboratingBusinesses.isEmpty) {
            _businessController.fetchCollaboratingBusinesses();
          }
          break;
      }
    });

    _scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    if (_tabController.index != 0) return;

    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_businessController.isPaginating.value &&
        !_businessController.isLimit.value) {
      _businessController.fetchAllBusinesses();
    }

    if (_scrollController.position.userScrollDirection ==
        ScrollDirection.reverse) {
      _navController.isVisible.value = false;
    } else {
      _navController.isVisible.value = true;
    }
  }

  Future<void> _openShowInterest(
    BuildContext context,
    BusinessModel business,
  ) async {
    await _businessController.loadMyInterestsForBusiness(business.id);
    if (!context.mounted) return;

    final sent = _businessController.sentInterestsFor(business.id);
    final result = await showBusinessInterestSheet(
      context: context,
      business: business,
      sentInterestTypes: sent,
      onSubmit: (type, message) => _businessController.showInterest(
        business.id,
        type,
        message: message,
      ),
    );

    if (!context.mounted) return;

    if (result == true) {
      Get.snackbar(
        'Interest sent',
        'Your interest was sent to the business owner.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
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
      child: Scaffold(
        backgroundColor: AppColors.surface,
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.primary,
          onPressed: () => Get.toNamed(AppRoutes.businessCreate),
          child: const Icon(Iconsax.add, color: AppColors.white),
        ),
        body: SafeArea(
          child: Stack(
            children: [
              Obx(
                () => Padding(
                  padding: EdgeInsets.only(
                    top: _navController.isVisible.value ? 110 : 50,
                  ),
                  child: Column(
                    children: [
                      TabBar(
                        controller: _tabController,
                        labelColor: AppColors.primary,
                        indicatorColor: AppColors.primary,
                        tabs: const [
                          Tab(text: 'Discover'),
                          Tab(text: 'My Businesses'),
                          Tab(text: 'Collaborating'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildDiscoverTab(),
                            _buildMyBusinessTab(),
                            _buildCollaboratingTab(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _buildAppBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDiscoverTab() {
    return Obx(() {
      final list = _businessController.allBusinesses;

      if (_businessController.isLoading.value && list.isEmpty) {
        return _buildLoader();
      }

      if (list.isEmpty) {
        return _buildEmptyState(
            'No businesses found', 'Be the first to add your business!');
      }

      return ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount:
            list.length + (_businessController.isPaginating.value ? 1 : 0),
        itemBuilder: (_, index) {
          if (index == list.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final business = list[index];
          final currentUserId = _navController.currentUser.value?.id ?? '';
          final isOwner = business.ownerId == currentUserId;
          final sent = _businessController.sentInterestsFor(business.id);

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
        },
      );
    });
  }

  Widget _buildMyBusinessTab() {
    return Obx(() {
      final list = _businessController.myBusinesses;

      if (list.isEmpty) {
        return _buildEmptyState(
            'No businesses yet', 'Create your first business!');
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: list.length,
        itemBuilder: (_, index) {
          final business = list[index];
          return BusinessFeedCard(
            business: business,
            isOwner: true,
            sentInterestTypes: const [],
            onViewDetails: () => Get.toNamed(
              AppRoutes.businessDetails,
              arguments: business.id,
            ),
            onEdit: () => Get.toNamed(
              AppRoutes.businessEdit,
              arguments: business,
            ),
          );
        },
      );
    });
  }

  Widget _buildCollaboratingTab() {
    return Obx(() {
      final list = _businessController.collaboratingBusinesses;

      if (list.isEmpty) {
        return _buildEmptyState(
            'Not collaborating yet', 'Find businesses to collaborate with!');
      }

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: list.length,
        itemBuilder: (_, index) {
          final business = list[index];
          return BusinessFeedCard(
            business: business,
            isOwner: false,
            sentInterestTypes:
                _businessController.sentInterestsFor(business.id),
            onViewDetails: () => Get.toNamed(
              AppRoutes.businessDetails,
              arguments: business.id,
            ),
            onShowInterest: () => _openShowInterest(context, business),
          );
        },
      );
    });
  }

  Widget _buildAppBar() {
    return Obx(() => AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          top: _navController.isVisible.value ? 0 : -60,
          left: 0,
          right: 0,
          child: TCustomAppBar(
            currentUser: _navController.currentUser.value,
            textEditingController: _searchController,
          ),
        ));
  }

  Widget _buildLoader() => FeedSkeletons.businessList();

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Iconsax.building_4, size: 70, color: AppColors.grey),
          const SizedBox(height: 16),
          Text(title, style: AppTextStyles.style(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(subtitle),
        ],
      ),
    );
  }
}
